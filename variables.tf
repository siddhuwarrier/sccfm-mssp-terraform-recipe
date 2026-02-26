variable "base_url" {
  type        = string
  description = "The base URL of the SCC Firewall Manager API"
}

variable "api_token" {
  type        = string
  sensitive   = true
  description = "The API token for authenticating with the SCC Firewall Manager API"
}

variable "managed_tenants" {
  type = list(object({
    name         = string
    display_name = string
  }))
  description = "List of tenants to provision in the MSP portal"
  default     = []
}

variable "msp_portal_users" {
  type = list(object({
    name         = string
    first_name = string
    last_name = string
    role = string
  }))
  description = "List of MSP portal users"
  default     = []
}