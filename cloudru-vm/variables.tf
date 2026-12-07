variable "project_id" {
  description = "ID проекта Cloud.ru Evolution"
  type        = string
}

variable "zone" {
  description = "Зона размещения ВМ"
  type        = string
  default     = "ru.AZ-2"
}

variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "subnet_id" {
  description = "ID подсети для сетевого интерфейса"
  type        = string
}

variable "security_group_id" {
  description = "ID группы безопасности"
  type        = string
}

variable "cloud_init_userdata" {
  description = "Cloud-init конфигурация в обычном текстовом виде"
  type        = string
  default     = null
  nullable    = true
}

variable "disk_name" {
  description = "Имя загрузочного диска"
  type        = string
}

variable "options" {
  description = "Group options"
  type = object({
    flavor             = optional(string, "gen-1-1")
    disk_size          = optional(number, 10)
    disk_type          = optional(string, "HDD")
    bootable           = optional(bool, true)
    attach_external_ip = optional(bool, false)
    image_id           = optional(string, null)
    encrypted          = optional(bool, false)
    readonly           = optional(bool, false)
    shared             = optional(bool, false)
    description        = optional(string, null)
  })
  default = {}
  validation {
    condition     = var.options.image_id != null
    error_message = "The image_id must have a valid value."
  }
}
