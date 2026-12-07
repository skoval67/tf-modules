output "id" {
  value = openstack_networking_network_v2.this.id
}

output "region" {
  value = openstack_networking_network_v2.this.region
}

output "subnets" {
  description = "Subnet information"

  value = {
    for key, subnet in openstack_networking_subnet_v2.this :
    key => {
      id   = subnet.id
      name = subnet.name
      cidr = subnet.cidr
    }
  }
}