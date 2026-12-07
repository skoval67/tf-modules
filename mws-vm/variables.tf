variable "vm_name" {
  description = "Name of the virtual machine"
  type        = string
}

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

variable "subnet" {
  description = "Subnet where the VM will be deployed"
  type = object({
    id     = string
    region = string
    name   = string
    cidr   = string
  })
}

variable "cloud_init_userdata" {
  description = "Cloud-init user-data configuration"
  type        = string
  default     = null
  nullable    = true
}

variable "disks" {
  description = "Map of virtual machine disks"

  type = map(object({
    name     = string
    boot     = optional(bool, false)
    type     = optional(string, "diskTypes/nbs-pl2")
    iops     = optional(number, 1000)
    size     = optional(string, "10GB")
    image_id = optional(string, null)
  }))

  validation {
    condition     = length([for disk in values(var.disks) : disk if disk.boot]) == 1
    error_message = "Exactly one disk must have boot = true."
  }
  validation {
    condition     = alltrue([for disk in values(var.disks) : !disk.boot || (disk.image_id != null && trimspace(disk.image_id) != "")])
    error_message = "The boot disk must have a valid image_id."
  }
  validation {
    condition     = length(distinct([for disk in values(var.disks) : disk.name])) == length(var.disks)
    error_message = "Disk names must be unique."
  }
}

variable "options" {
  description = "Virtual machine configuration options"

  type = object({
    vm_type                   = optional(string, "base-2-4")
    zone                      = optional(string, "ru-central1-a")
    power                     = optional(string, "ON")
    graceful_shutdown_timeout = optional(string, "30s")
    local_domain              = optional(string, "local")
    ip_forwarding             = optional(bool, false)
    service_account           = optional(string, null) # Id сервисного аккаунта
    display_name              = optional(string, null)
    description               = optional(string, null)
    assign_external_ip        = optional(bool, false)
  })

  validation {
    condition     = startswith(var.options.zone, "${trimprefix(var.subnet.region, "rm/regions/")}-")
    error_message = "The VM zone must belong to the same region as the subnet."
  }

  default = {}
}