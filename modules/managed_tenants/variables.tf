variable "managed_tenants" {
  type = list(object({
    name         = string
    display_name = string
    firewalls = optional(object({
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
    }), { asas = [], ftds = [] })
  }))
  description = "List of tenants to provision in the MSP portal"
  default     = []
}

variable "managed_tenants_to_import" {
  type = list(object({
    name = string
    firewalls = optional(object({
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
    }), { asas = [], ftds = [] })
  }))
  description = "List of existing MSP portal tenants to import into Terraform state"
  default     = []
}