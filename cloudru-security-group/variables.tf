variable "project_id" {
  description = "Идентификатор проекта"
  type        = string
}

variable "name" {
  description = "Security group name"
  type        = string
}

variable "zone" {
  description = "Зона доступности"
  type        = string
  default     = "ru.AZ-2"
}

variable "description" {
  type     = string
  default  = null
  nullable = true
}

variable "ingress_rules" {
  description = "Список входящих правил группы безопасности"

  type = map(object({
    port_range       = string
    description      = string
    remote_ip_prefix = string
    ip_protocol      = optional(string, "IP_PROTOCOL_TCP")
  }))
}

variable "egress_rules" {
  description = "Список исходящих правил группы безопасности"

  type = map(object({
    port_range       = string
    description      = string
    remote_ip_prefix = string
    ip_protocol      = optional(string, "IP_PROTOCOL_TCP")
  }))

  default = {
    all = {
      port_range       = "any"
      description      = "Разрешить весь исходящий трафик"
      remote_ip_prefix = "0.0.0.0/0"
      ip_protocol      = "IP_PROTOCOL_ANY"
    }
  }
}
