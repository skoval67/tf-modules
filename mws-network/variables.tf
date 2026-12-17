variable "name" {
  description = "Имя сети"
  type        = string
}

variable "project" {
  description = "Путь к проекту"
  type        = string
  default     = null
  nullable    = true
}

variable "subnets" {
  description = "Map of VPC subnets"

  type = map(object({
    name    = string
    address = string
    region  = optional(string, "ru-central1")

    dhcp_options = optional(object({
      domain_name         = optional(string)
      domain_name_servers = optional(list(string))
      ntp_servers         = optional(list(string))
    }), null)
  }))

  validation {
    condition     = length(distinct([for subnet in values(var.subnets) : subnet.name])) == length(var.subnets)
    error_message = "Subnet names must be unique."
  }
}
