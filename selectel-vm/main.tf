resource "openstack_networking_port_v2" "this" {
  name       = "${var.vm_name}-port"
  region     = var.region
  network_id = var.network_id

  security_group_ids = var.security_group_ids

  fixed_ip {
    subnet_id = var.subnet_id
  }
}

resource "openstack_networking_floatingip_v2" "this" {
  count = var.assign_floating_ip ? 1 : 0

  region = var.region
  pool   = var.floating_ip_pool
}

resource "openstack_networking_floatingip_associate_v2" "this" {
  count = var.assign_floating_ip ? 1 : 0

  region      = var.region
  port_id     = openstack_networking_port_v2.this.id
  floating_ip = openstack_networking_floatingip_v2.this[0].address
}

resource "openstack_compute_instance_v2" "this" {
  name       = var.vm_name
  region     = var.region
  image_name = var.image_name
  flavor_id  = var.flavor_id

  tags = var.vm_tags

  network {
    port = openstack_networking_port_v2.this.id
  }

  user_data = var.cloud_init_userdata

  lifecycle {
    ignore_changes = [user_data]
  }
}
