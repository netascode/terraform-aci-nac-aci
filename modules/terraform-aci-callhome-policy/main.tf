locals {
  # Classic Call Home and Smart Call Home share everything but these names
  smart       = var.type == "smart"
  group_class = local.smart ? "callhomeSmartGroup" : "callhomeGroup"
  group_rn    = local.smart ? "smartgroup" : "chgroup"
  dest_class  = local.smart ? "callhomeSmartDest" : "callhomeDest"
  dest_rn     = local.smart ? "smartdest" : "dest"
}

# resource names are kept for both variants, `var.type` changes the class
resource "aci_rest_managed" "callhomeGroup" {
  dn         = "uni/fabric/${local.group_rn}-${var.name}"
  class_name = local.group_class
  content = {
    name  = var.name
    descr = var.description
  }
}

resource "aci_rest_managed" "callhomeProf" {
  dn         = "${aci_rest_managed.callhomeGroup.dn}/prof"
  class_name = "callhomeProf"
  content = {
    name       = "callhome"
    adminState = var.admin_state == true ? "enabled" : "disabled"
    port       = coalesce(var.port, var.secure_smtp ? 587 : 25)
    secureSmtp = var.secure_smtp == true ? "yes" : "no"
    username   = var.secure_smtp ? var.smtp_username : ""
    pwd        = var.secure_smtp ? var.smtp_password : ""
    from       = var.from_email
    replyTo    = var.reply_to_email
    email      = var.customer_contact_email
    phone      = var.phone_contact
    contact    = var.contact_information
    addr       = var.street_address
    contract   = var.contract_id
    customer   = var.customer_id
    site       = var.site_id
  }

  lifecycle {
    # the APIC never returns the stored password
    ignore_changes = [content["pwd"]]
  }
}

resource "aci_rest_managed" "callhomeSmtpServer" {
  dn         = "${aci_rest_managed.callhomeProf.dn}/smtp"
  class_name = "callhomeSmtpServer"
  content = {
    host = var.smtp_server
  }
}

resource "aci_rest_managed" "fileRsARemoteHostToEpg" {
  count      = var.mgmt_epg_name != null && var.mgmt_epg_type != null ? 1 : 0
  dn         = "${aci_rest_managed.callhomeSmtpServer.dn}/rsARemoteHostToEpg"
  class_name = "fileRsARemoteHostToEpg"
  content = {
    tDn = var.mgmt_epg_type == "oob" ? "uni/tn-mgmt/mgmtp-default/oob-${var.mgmt_epg_name}" : "uni/tn-mgmt/mgmtp-default/inb-${var.mgmt_epg_name}"
  }
}

resource "aci_rest_managed" "callhomeDest" {
  for_each   = { for dest in var.destinations : dest.name => dest }
  dn         = "${aci_rest_managed.callhomeGroup.dn}/${local.dest_rn}-${each.value.name}"
  class_name = local.dest_class
  content = merge({
    name         = each.value.name
    adminState   = each.value.admin_state == true ? "enabled" : "disabled"
    email        = each.value.email
    format       = each.value.format
    rfcCompliant = each.value.rfc_compliant == true ? "yes" : "no"
    },
    # `level` and `maximum_size` only exist on classic Call Home destinations
    local.smart ? {} : {
      urgency = each.value.level
      maxSize = each.value.maximum_size
  })
}
