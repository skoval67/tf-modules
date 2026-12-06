
variable "name" {
  description = "Security group name"
  type        = string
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
