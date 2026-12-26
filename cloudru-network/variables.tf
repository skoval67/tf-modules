variable "project_id" {
  description = "ID проекта Cloud.ru Evolution"
  type        = string
}

variable "zone" {
  description = "Зона размещения ВМ"
  type        = string
  default     = "ru.AZ-2"
}

variable "name" {
  description = "Подсеть для ВМ"
  type        = string
}

variable "subnet_address" {
  type        = string
  description = "CIDR подсети"
}

variable "vpc_id" {
  type        = string
  description = "VPC проекта"
}

variable "options" {
  description = "Group options"
  type = object({
    routed_network = optional(bool, true)
    default        = optional(bool, true)
    dns_servers    = optional(list(string), ["8.8.4.4", "8.8.8.8"])
    description    = optional(string, null)
  })
  default = {}
}
