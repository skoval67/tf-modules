data "openstack_networking_network_v2" "external" {
  external = var.external
  region   = var.region
}

resource "openstack_networking_network_v2" "this" {
  name           = var.network_name
  admin_state_up = var.admin_state_up
  region         = var.region
}

resource "openstack_networking_subnet_v2" "this" {
  for_each = var.subnets

  name       = each.value.name
  region     = var.region
  network_id = openstack_networking_network_v2.this.id

  cidr       = each.value.cidr
  ip_version = each.value.ip_version

  enable_dhcp     = each.value.enable_dhcp
  dns_nameservers = each.value.dns_nameservers
}

resource "openstack_networking_router_v2" "router" {
  name                = "${var.network_name}-router"
  external_network_id = data.openstack_networking_network_v2.external.id
  region              = var.region
}

resource "openstack_networking_router_interface_v2" "this" {
  for_each = openstack_networking_subnet_v2.this

  router_id = openstack_networking_router_v2.router.id
  subnet_id = each.value.id
  region    = var.region
}
