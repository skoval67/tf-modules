
variable "name" {
  description = "Security group name"
  type        = string
}

variable "region" {
  type        = string
  description = "The region in which to obtain the V2 Networking client. If omitted, the region argument of the provider is used."
  default     = null
}

variable "ingress_rules" {
  description = "Список входящих правил группы безопасности"

  type = map(object({
    ethertype        = optional(string, "IPv4")
    protocol         = optional(string, "tcp")
    port_range_min   = number
    port_range_max   = optional(number)
    remote_ip_prefix = optional(string, "0.0.0.0/0")
  }))
}
