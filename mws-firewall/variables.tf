variable "network" {
  description = "ID of the VPC network"
  type        = string
}

variable "project" {
  description = "Путь к проекту"
  type        = string
  default     = null
  nullable    = true
}

variable "rules" {
  description = "Map of firewall rules"

  type = map(object({
    dest         = list(string)
    ports        = list(string)
    display_name = optional(string)
    priority     = optional(number, 1000)
    direction    = optional(string, "INGRESS")
    action       = optional(string, "ALLOW")
    source       = optional(list(string), ["0.0.0.0/0"])
    active       = optional(bool, true)
  }))
}