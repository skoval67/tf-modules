resource "cloudru_evolution_compute_disk" "this" {
  project_id = var.project_id
  name       = var.disk_name
  size       = var.options.disk_size

  zone = {
    name = var.zone
  }

  disk_type = {
    name = var.options.disk_type
  }

  description = "Загрузочный диск для ВМ"
  bootable    = var.options.bootable

  image = {
    id = var.options.image_id
  }

  encrypted = var.options.encrypted
  readonly  = var.options.readonly
  shared    = var.options.shared
}

resource "cloudru_evolution_compute_external_ip" "this" {
  count = var.options.attach_external_ip ? 1 : 0

  project_id = var.project_id
  name       = "${var.vm_name}-external-ip"

  zone = {
    name = var.zone
  }
}

resource "cloudru_evolution_compute_interface" "this" {
  project_id = var.project_id
  name       = "${var.vm_name}-interface"

  zone = {
    name = var.zone
  }

  description = "Сетевой интерфейс ВМ ${var.vm_name}"

  subnet = {
    id = var.subnet_id
  }

  interface_security_enabled = true

  security_groups = [
    {
      id = var.security_group_id
    }
  ]

  attach_external_ip = var.options.attach_external_ip ? {
    id = cloudru_evolution_compute_external_ip.this[0].id
  } : null

  type = "INTERFACE_TYPE_REGULAR"
}

resource "cloudru_evolution_compute_vm" "this" {
  project_id = var.project_id
  name       = var.vm_name

  zone = {
    name = var.zone
  }

  flavor = {
    name = var.options.flavor
  }

  description = var.options.description

  disks = [
    {
      id = cloudru_evolution_compute_disk.this.id
    }
  ]

  network_interfaces = [
    {
      id = cloudru_evolution_compute_interface.this.id
    }
  ]

  cloud_init_userdata = var.cloud_init_userdata != null ? base64encode(var.cloud_init_userdata) : null
  lifecycle {
    ignore_changes = [cloud_init_userdata]
  }
}
