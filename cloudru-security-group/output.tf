output "security_group_id" {
  description = "ID созданной группы безопасности"
  value       = cloudru_evolution_compute_security_group.this.id
}