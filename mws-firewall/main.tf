resource "mws_vpc_firewall_rule" "this" {
  for_each = var.rules

  project = var.project
  metadata = {
    display_name = coalesce(each.value.display_name, each.key)
  }

  firewall_rule = each.key
  network       = var.network

  priority  = each.value.priority
  direction = each.value.direction
  action    = each.value.action

  source = {
    spec = {
      cidrs = each.value.source
    }
  }

  destination = {
    spec = {
      cidrs = each.value.dest
    }
  }

  proto_ports = each.value.ports
  active      = each.value.active
}