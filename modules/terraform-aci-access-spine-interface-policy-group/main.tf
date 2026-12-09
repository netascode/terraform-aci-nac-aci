resource "aci_rest_managed" "infraSpAccPortGrp" {
  dn         = "uni/infra/funcprof/spaccportgrp-${var.name}"
  class_name = "infraSpAccPortGrp"
  content = {
    name = var.name
  }

  dynamic "child" {
    for_each = var.link_level_policy != "" && var.bulk_interface_policy_groups ? [true] : []
    content {
      rn         = "rshIfPol"
      class_name = "infraRsHIfPol"
      content = {
        tnFabricHIfPolName = var.link_level_policy
      }
      content_on_destroy = {
        tnFabricHIfPolName = ""
      }
    }
  }

  dynamic "child" {
    for_each = var.cdp_policy != "" && var.bulk_interface_policy_groups ? [true] : []
    content {
      rn         = "rscdpIfPol"
      class_name = "infraRsCdpIfPol"
      content = {
        tnCdpIfPolName = var.cdp_policy
      }
      content_on_destroy = {
        tnCdpIfPolName = ""
      }
    }
  }

  dynamic "child" {
    for_each = var.macsec_interface_policy != "" && var.bulk_interface_policy_groups ? [true] : []
    content {
      rn         = "rsmacsecIfPol"
      class_name = "infraRsMacsecIfPol"
      content = {
        tnMacsecIfPolName = var.macsec_interface_policy
      }
      content_on_destroy = {
        tnMacsecIfPolName = ""
      }
    }
  }

  dynamic "child" {
    for_each = var.aaep != "" && var.bulk_interface_policy_groups ? [true] : []
    content {
      rn         = "rsattEntP"
      class_name = "infraRsAttEntP"
      content = {
        tDn = "uni/infra/attentp-${var.aaep}"
      }
    }
  }
}

resource "aci_rest_managed" "infraRsHIfPol" {
  count      = var.link_level_policy != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.infraSpAccPortGrp.dn}/rshIfPol"
  class_name = "infraRsHIfPol"
  content = {
    tnFabricHIfPolName = var.link_level_policy
  }
  content_on_destroy = {
    tnFabricHIfPolName = ""
  }
}

resource "aci_rest_managed" "infraRsCdpIfPol" {
  count      = var.cdp_policy != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.infraSpAccPortGrp.dn}/rscdpIfPol"
  class_name = "infraRsCdpIfPol"
  content = {
    tnCdpIfPolName = var.cdp_policy
  }
  content_on_destroy = {
    tnCdpIfPolName = ""
  }
}

resource "aci_rest_managed" "infraRsMacsecIfPol" {
  count      = var.macsec_interface_policy != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.infraSpAccPortGrp.dn}/rsmacsecIfPol"
  class_name = "infraRsMacsecIfPol"
  content = {
    tnMacsecIfPolName = var.macsec_interface_policy
  }
  content_on_destroy = {
    tnMacsecIfPolName = ""
  }
}

resource "aci_rest_managed" "infraRsAttEntP" {
  count      = var.aaep != "" && !var.bulk_interface_policy_groups ? 1 : 0
  dn         = "${aci_rest_managed.infraSpAccPortGrp.dn}/rsattEntP"
  class_name = "infraRsAttEntP"
  content = {
    tDn = "uni/infra/attentp-${var.aaep}"
  }
}
