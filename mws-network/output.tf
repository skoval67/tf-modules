output "network" {
  description = "Атрибут network созданной сети"
  value       = mws_vpc_network.this.network
}

output "subnets" {
  description = "Subnet information"

  value = {
    for key, subnet in mws_vpc_subnet.this :
    key => {
      id     = subnet.metadata.id
      region = subnet.region
      name   = subnet.subnet
      cidr   = subnet.cidr
    }
  }
}