locals {
  # `dir` is the base directory of the `fileset()` call, not part of the pattern,
  # so both relative and absolute paths resolve. A pattern cannot match an
  # absolute path, which used to make such a directory contribute no files at all.
  yaml_strings_directories = flatten([
    for dir in var.yaml_directories : [
      for file in fileset(dir, "*.{yml,yaml}") : file("${trimsuffix(dir, "/")}/${file}")
    ]
  ])
  empty_yaml_directories = [
    for dir in var.yaml_directories : dir
    if length(fileset(dir, "*.{yml,yaml}")) == 0
  ]
  yaml_strings_files = [
    for file in var.yaml_files : file(file)
  ]
  model_strings   = length(keys(var.model)) != 0 ? [yamlencode(var.model)] : []
  model_string    = provider::utils::yaml_merge(concat(local.yaml_strings_directories, local.yaml_strings_files, local.model_strings))
  model           = yamldecode(local.model_string)
  user_defaults   = { "defaults" : try(local.model["defaults"], {}) }
  defaults_string = provider::utils::yaml_merge([file("${path.module}/defaults/defaults.yaml"), yamlencode(local.user_defaults)])
  defaults        = yamldecode(local.defaults_string)["defaults"]
  user_modules    = { "modules" : try(local.model["modules"], {}) }
  modules_string  = provider::utils::yaml_merge([file("${path.module}/defaults/modules.yaml"), yamlencode(local.user_modules)])
  modules         = yamldecode(local.modules_string)["modules"]
}

resource "terraform_data" "validation" {
  lifecycle {
    precondition {
      condition     = length(var.yaml_directories) != 0 || length(var.yaml_files) != 0 || length(keys(var.model)) != 0
      error_message = "Either `yaml_directories`,`yaml_files` or a non-empty `model` value must be provided."
    }
    precondition {
      condition     = length(local.empty_yaml_directories) == 0
      error_message = "No `*.yml`/`*.yaml` files found in: ${join(", ", local.empty_yaml_directories)}. Check that each path in `yaml_directories` exists and holds at least one YAML file."
    }
  }
}

resource "local_sensitive_file" "defaults" {
  count    = var.write_default_values_file != "" ? 1 : 0
  content  = local.defaults_string
  filename = var.write_default_values_file
}
