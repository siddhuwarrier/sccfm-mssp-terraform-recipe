variable "api_token" {
  type        = string
  sensitive   = true
  description = "API token for the automation user in this managed tenant"
}

variable "base_url" {
  type        = string
  description = "Base URL for the SCC Firewall Manager API for this managed tenant"
}

variable "firewalls" {
  type = object({
    asas = optional(list(object({
      name               = string
      connector_type     = string
      socket_address     = string
      username           = string
      password           = string
      ignore_certificate = bool
      connector_name     = optional(string)
      labels             = optional(set(string))
      grouped_labels     = optional(map(set(string)))
    })), [])
    ftds = optional(list(object({
      name             = string
      licenses         = set(string)
      virtual          = bool
      performance_tier = optional(string)
      labels           = optional(set(string))
      grouped_labels   = optional(map(set(string)))
      ip_address       = string
      password         = string
      bastion_host     = optional(string)
      bastion_port     = optional(number, 22)
      bastion_username = optional(string)
      bastion_password = optional(string)
    })), [])
  })
  description = "Firewalls to onboard in this managed tenant"
  default     = { asas = [], ftds = [] }
}
