resource "aci_rest_managed" "fabricSpPortPGrp" {
  dn         = "uni/fabric/funcprof/spportgrp-${var.name}"
  class_name = "fabricSpPortPGrp"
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

  dynamic "child" {
    for_each = var.macsec_policy != "" && var.bulk_interface_policy_groups ? [true] : []
    content {
      rn         = "rsmacsecFabIfPol"
      class_name = "fabricRsMacsecFabIfPol"
      content = {
        tnMacsecFabIfPolName = var.macsec_policy
      }
      content_on_destroy = {
        tnMacsecFabIfPolName = ""
      }
    }
  }
}

resource "aci_rest_managed" "fabricRsFIfPol" {
  count      = var.link_level_policy != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.fabricSpPortPGrp.dn}/rsfIfPol"
  class_name = "fabricRsFIfPol"
  content = {
    tnFabricFIfPolName = var.link_level_policy
  }
  content_on_destroy = {
    tnFabricFIfPolName = ""
  }
}

resource "aci_rest_managed" "fabricRsMacsecFabIfPol" {
  count      = var.macsec_policy != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.fabricSpPortPGrp.dn}/rsmacsecFabIfPol"
  class_name = "fabricRsMacsecFabIfPol"
  content = {
    tnMacsecFabIfPolName = var.macsec_policy
  }
  content_on_destroy = {
    tnMacsecFabIfPolName = ""
  }
}
