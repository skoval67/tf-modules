resource "mws_vpc_network" "this" {
  network = var.name
  project = var.project
}

resource "mws_vpc_subnet" "this" {
  for_each = var.subnets

  network      = mws_vpc_network.this.network # ссылка на сеть
  subnet       = each.value.name              # имя подсети
  cidr         = each.value.address           # СIDR
  dhcp_options = each.value.dhcp_options
  region       = "rm/regions/${each.value.region}"
  project      = var.project
}
