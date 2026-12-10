resource "cloudru_evolution_compute_subnet" "this" {
  project_id = var.project_id
  name       = var.name

  zone = {
    name = var.zone
  }

  description    = var.options.description
  subnet_address = var.subnet_address
  routed_network = var.options.routed_network
  default        = var.options.default
  vpc_id         = var.vpc_id

  dns_servers = {
    value = var.options.dns_servers
  }
}
