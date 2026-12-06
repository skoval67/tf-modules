variable "name" {
  description = "Security group name"
  type        = string
}

variable "network_id" {
  description = "VPC network id"
  type        = string
}

variable "ingresses" {
  description = "Ingress rules"
  type = list(object({
    protocol           = optional(string, "ANY")
    cidr               = optional(list(string), [])
    sg_id              = optional(string, "")
    port               = optional(number, -1)
    from_port          = optional(number, -1)
    to_port            = optional(number, -1)
    predefined_target  = optional(string, "")
  }))
  default = []
}
