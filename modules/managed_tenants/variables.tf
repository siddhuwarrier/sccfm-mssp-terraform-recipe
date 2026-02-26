variable "managed_tenants" {
  type = list(object({
    name         = string
    display_name = string
  }))
  description = "List of tenants to provision in the MSP portal"
  default     = []
}
