variable "network_name" {
  type = string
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
  description = "The administrative state of the network."
  type        = bool
  default     = true
}

variable "external" {
  description = "Specifies whether the network resource has the external routing facility."
  type        = bool
  default     = true
}

variable "region" {
  type        = string
  description = "The region in which to obtain the V2 Networking client. If omitted, the region argument of the provider is used."
  default     = null
}
