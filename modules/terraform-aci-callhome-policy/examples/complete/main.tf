module "aci_callhome_policy" {
  source  = "netascode/nac-aci/aci//modules/terraform-aci-callhome-policy"
  version = ">= 0.8.0"

  type                   = "classic"
  name                   = "CALLHOME1"
  description            = "My Description"
  admin_state            = true
  port                   = 587
  secure_smtp            = true
  smtp_server            = "smtp.example.com"
  smtp_username          = "user1"
  smtp_password          = "password1"
  mgmt_epg_type          = "oob"
  mgmt_epg_name          = "OOB1"
  from_email             = "from@example.com"
  reply_to_email         = "reply@example.com"
  customer_contact_email = "contact@example.com"
  phone_contact          = "+1-555-0100"
  contact_information    = "Network team"
  street_address         = "1 Main Street"
  contract_id            = "CONTRACT1"
  customer_id            = "CUSTOMER1"
  site_id                = "SITE1"
  destinations = [{
    name          = "DEST1"
    admin_state   = true
    level         = "alert"
    email         = "admin@example.com"
    format        = "xml"
    maximum_size  = 1000000
    rfc_compliant = false
  }]
}
