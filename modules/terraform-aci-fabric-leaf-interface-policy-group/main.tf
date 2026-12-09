resource "aci_rest_managed" "fabricLePortPGrp" {
  dn         = "uni/fabric/funcprof/leportgrp-${var.name}"
  class_name = "fabricLePortPGrp"
  content = {
    name  = var.name
    descr = var.description
  }

  dynamic "child" {
    for_each = var.link_level_policy != "" && var.bulk_interface_policy_groups ? [true] : []
    content {
      rn         = "rsfIfPol"
      class_name = "fabricRsFIfPol"
      content = {
        tnFabricFIfPolName = var.link_level_policy
      }
      content_on_destroy = {
        tnFabricFIfPolName = ""
      }
    }
  }
}

resource "aci_rest_managed" "fabricRsFIfPol" {
  count      = var.link_level_policy != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.fabricLePortPGrp.dn}/rsfIfPol"
  class_name = "fabricRsFIfPol"
  content = {
    tnFabricFIfPolName = var.link_level_policy
  }
  content_on_destroy = {
    tnFabricFIfPolName = ""
  }
}

