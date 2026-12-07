variable "network_id" {
  description = "ID сети"
  type        = string
}

variable "subnet_id" {
  description = "ID подсети для сетевого интерфейса"
  type        = string
}

variable "security_group_ids" {
  type    = list(string)
  default = []
}

variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "cloud_init_userdata" {
  description = "Cloud-init конфигурация в обычном текстовом виде"
  type        = string
  default     = null
}

variable "image_name" {
  description = "Имя загрузочного образа"
  type        = string
}

variable "flavor_id" {
  type = string
}

variable "vm_tags" {
  description = "Tags assigned to the VM"
  type        = set(string)
  default     = []
}

variable "assign_floating_ip" {
  description = "Assign a public Floating IP to the VM"
  type        = bool
  default     = false
}

variable "floating_ip_pool" {
  type    = string
  default = "external-network"
}

variable "region" {
  type        = string
  description = "The region in which to obtain the V2 Networking client. If omitted, the region argument of the provider is used."
  default     = null
}
