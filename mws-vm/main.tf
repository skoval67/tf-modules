resource "mws_vpc_address" "this" {
  network = var.network
  project = var.project
  subnet  = var.subnet.id
  address = "${var.vm_name}-primary-address"
}

resource "mws_vpc_external_address" "this" {
  count = var.options.assign_external_ip ? 1 : 0

  project          = var.project
  external_address = "${var.vm_name}-external-address"
  region           = var.subnet.region
}

resource "mws_compute_disk" "this" {
  for_each = var.disks

  project   = var.project
  disk      = "${var.vm_name}-${each.value.name}"
  disk_type = each.value.type
  iops      = each.value.iops
  size      = each.value.size
  source    = each.value.image_id != null ? { image = each.value.image_id } : null
  zone      = var.options.zone
}

resource "mws_compute_virtual_machine" "this" {
  virtual_machine = var.vm_name
  vm_type         = "vmTypes/${var.options.vm_type}"
  zone            = var.options.zone
  project         = var.project
  service_account = var.options.service_account

  hardware = {
    power                     = var.options.power
    graceful_shutdown_timeout = var.options.graceful_shutdown_timeout
  }

  os = {
    hostname     = var.vm_name
    local_domain = var.options.local_domain

    metadata = {
      attributes = var.cloud_init_userdata == null ? {} : {
        user-data = var.cloud_init_userdata
      }
    }
  }

  storage = {
    disks = [for key, disk in var.disks : {
      name = disk.name
      boot = disk.boot

      disk = {
        ref = mws_compute_disk.this[key].metadata.id
      }
    }]
  }

  network = {
    network_interfaces = [
      {
        name                  = "${var.vm_name}-primary-interface"
        primary               = true
        ip_forwarding_enabled = var.options.ip_forwarding
        addresses = [
          {
            address = {
              ref = mws_vpc_address.this.metadata.id
            }
            one_to_one_nat = var.options.assign_external_ip ? {
              external = {
                address = {
                  ref = mws_vpc_external_address.this[0].metadata.id
                }
              }
            } : null
          }
        ]
      }
    ]
  }

  metadata = {
    display_name = var.options.display_name
    description  = var.options.description
  }
}