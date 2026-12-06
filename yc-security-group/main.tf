resource "yandex_vpc_security_group" "this" {
  name       = var.name
  network_id = var.network_id

  egress {
    protocol       = "ANY"
    description    = "any"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 1
    to_port        = 65535
  }

  dynamic "ingress" {
    for_each = var.ingresses
    content {
      protocol          = ingress.value.protocol
      v4_cidr_blocks    = ingress.value.cidr
      security_group_id = ingress.value.sg_id
      port              = ingress.value.port
      from_port         = ingress.value.from_port
      to_port           = ingress.value.to_port
      predefined_target = ingress.value.predefined_target
    }
  }
}
