output "id" {
  value = mws_compute_virtual_machine.this.metadata.id
}

output "internal_ip" {
  value = mws_vpc_address.this.status.ip_address
}

output "external_ip" {
  value = mws_vpc_external_address.this.status.ip_address
}