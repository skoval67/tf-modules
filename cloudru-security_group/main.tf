resource "cloudru_evolution_compute_security_group" "this" {
  project_id = var.project_id
  name       = var.name

  zone = {
    name = var.zone
  }

  description = "Группа безопасности для ВМ"
}

# Ingress rules
resource "cloudru_evolution_compute_security_group_rule" "ingress" {
  for_each = var.ingress_rules

  security_group_id = cloudru_evolution_compute_security_group.this.id
  direction         = "TRAFFIC_DIRECTION_INGRESS"
  ether_type        = "ETHER_TYPE_IPV4"
  ip_protocol       = each.value.ip_protocol

  port_range       = each.value.port_range
  description      = each.value.description
  remote_ip_prefix = each.value.remote_ip_prefix
}

# Egress rules
resource "cloudru_evolution_compute_security_group_rule" "egress" {
  for_each = var.egress_rules

  security_group_id = cloudru_evolution_compute_security_group.this.id
  direction         = "TRAFFIC_DIRECTION_EGRESS"
  ether_type        = "ETHER_TYPE_IPV4"
  ip_protocol       = each.value.ip_protocol

  port_range       = each.value.port_range
  description      = each.value.description
  remote_ip_prefix = each.value.remote_ip_prefix
}
