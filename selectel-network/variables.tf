variable "network_name" {
  type = string
}

variable "external_network_id" {
  type        = string
  description = "External network ID for router"
}

variable "subnets" {
  description = "List of private subnets"

  type = map(object({
    name            = string
    cidr            = string
    ip_version      = optional(number, 4)
    enable_dhcp     = optional(bool, true)
    dns_nameservers = optional(list(string), ["8.8.8.8", "1.1.1.1"])
  }))
}

variable "admin_state_up" {
  description = "Group options"
  type        = bool
  default     = true
}
