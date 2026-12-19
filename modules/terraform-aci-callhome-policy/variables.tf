variable "type" {
  description = "Call Home type. Choices: `classic`, `smart`. `level` and `maximum_size` of destinations are only used for `classic`."
  type        = string

  validation {
    condition     = contains(["classic", "smart"], var.type)
    error_message = "Allowed values: `classic` or `smart`."
  }
}

variable "name" {
  description = "Call Home policy name."
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9_.:-]{1,64}$", var.name))
    error_message = "Allowed characters: `a`-`z`, `A`-`Z`, `0`-`9`, `_`, `.`, `:`, `-`. Minimum characters: 1. Maximum characters: 64."
  }
}

variable "description" {
  description = "Description."
  type        = string
  default     = ""

  validation {
    condition     = can(regex("^[a-zA-Z0-9\\\\!#$%()*,-./:;@ _{|}~?&+]{0,128}$", var.description))
    error_message = "Allowed characters: `a`-`z`, `A`-`Z`, `0`-`9`, `\\`, `!`, `#`, `$`, `%`, `(`, `)`, `*`, `,`, `-`, `.`, `/`, `:`, `;`, `@`, ` `, `_`, `{`, `|`, }`, `~`, `?`, `&`, `+`. Maximum characters: 128."
  }
}

variable "admin_state" {
  description = "Admin state."
  type        = bool
  default     = true
}

variable "port" {
  description = "The SMTP server port number. Minimum value: 1. Maximum value: 65535. Null means 25 (the APIC default), or 587 when `secure_smtp` is enabled."
  type        = number
  default     = null

  validation {
    condition     = var.port == null || (var.port >= 1 && var.port <= 65535)
    error_message = "Minimum value: 1. Maximum value: 65535."
  }
}

variable "secure_smtp" {
  description = "Use secure SMTP."
  type        = bool
  default     = false
}

variable "smtp_server" {
  description = "SMTP server hostname or IP."
  type        = string
}

variable "smtp_username" {
  description = "SMTP username. Only used when `secure_smtp` is enabled."
  type        = string
  default     = ""
}

variable "smtp_password" {
  description = "SMTP password. Only used when `secure_smtp` is enabled."
  type        = string
  default     = ""
  sensitive   = true
}

variable "mgmt_epg_type" {
  description = "Management EPG type. Choices: `inb`, `oob`. Null means no management EPG."
  type        = string
  default     = null

  validation {
    condition     = var.mgmt_epg_type == null || try(contains(["inb", "oob"], var.mgmt_epg_type), false)
    error_message = "Allowed values: `inb` or `oob`."
  }
}

variable "mgmt_epg_name" {
  description = "Management EPG name. Null means no management EPG is attached."
  type        = string
  default     = null
}

variable "from_email" {
  description = "The email address of the sender."
  type        = string
  default     = ""
}

variable "reply_to_email" {
  description = "The Reply-To email address for emails sent using the destination group policy."
  type        = string
  default     = ""
}

variable "customer_contact_email" {
  description = "The email address of the contact for the system or reply-to addresses used in the outgoing emails."
  type        = string
  default     = ""
}

variable "phone_contact" {
  description = "The contact phone number."
  type        = string
  default     = ""
}

variable "contact_information" {
  description = "The customer contact ID."
  type        = string
  default     = ""
}

variable "street_address" {
  description = "The contact address of the customer."
  type        = string
  default     = ""
}

variable "contract_id" {
  description = "The contract information provided by the customer."
  type        = string
  default     = ""
}

variable "customer_id" {
  description = "The customer for the Call Home profile."
  type        = string
  default     = ""
}

variable "site_id" {
  description = "The site ID provided by the customer. This is the ID of the network where the site is deployed."
  type        = string
  default     = ""
}

variable "destinations" {
  description = "List of destinations. Choices `format`: `aml`, `short-txt`, `xml`. Choices `level` (APIC `urgency`): `emergency`, `alert`, `critical`, `error`, `warning`, `notice`, `info`, `debug`. `level` and `maximum_size` are ignored for `smart`."
  type = list(object({
    name          = string
    admin_state   = optional(bool, true)
    level         = optional(string, "alert")
    email         = optional(string, "")
    format        = optional(string, "xml")
    maximum_size  = optional(number, 1000000)
    rfc_compliant = optional(bool, false)
  }))
  default = []

  validation {
    condition     = alltrue([for d in var.destinations : can(regex("^[a-zA-Z0-9_.:-]{1,64}$", d.name))])
    error_message = "`name`: allowed characters: `a`-`z`, `A`-`Z`, `0`-`9`, `_`, `.`, `:`, `-`. Minimum characters: 1. Maximum characters: 64."
  }

  validation {
    condition     = alltrue([for d in var.destinations : contains(["aml", "short-txt", "xml"], d.format)])
    error_message = "`format`: allowed values: `aml`, `short-txt` or `xml`."
  }

  validation {
    condition     = alltrue([for d in var.destinations : d.level == null || contains(["emergency", "alert", "critical", "error", "warning", "notice", "info", "debug"], d.level)])
    error_message = "`level`: allowed values: `emergency`, `alert`, `critical`, `error`, `warning`, `notice`, `info` or `debug`."
  }

  validation {
    condition     = alltrue([for d in var.destinations : d.maximum_size == null || (d.maximum_size >= 0 && d.maximum_size <= 5000000)])
    error_message = "`maximum_size`: minimum value: 0. Maximum value: 5000000."
  }
}
