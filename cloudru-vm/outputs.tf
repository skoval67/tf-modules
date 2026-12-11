output "vm_id" {
  description = "ID виртуальной машины"
  value       = cloudru_evolution_compute_vm.this.id
}

output "vm_name" {
  description = "Имя виртуальной машины"
  value       = cloudru_evolution_compute_vm.this.name
}

output "vm_internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = cloudru_evolution_compute_interface.this.ip_address
}
