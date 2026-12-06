output "id" {
  description = "ID созданной группы безопасности"
  value       = openstack_networking_secgroup_v2.this.id
}