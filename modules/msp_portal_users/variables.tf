variable "msp_portal_users" {
  type = list(object({
    name       = string
    first_name = string
    last_name  = string
    role       = string
  }))
  description = "List of MSP portal users"
  default     = []
}