# Terraform Modules for Multi-Cloud Infrastructure

A collection of reusable Terraform modules for provisioning and managing cloud infrastructure across multiple cloud providers.

The repository provides modular and reusable infrastructure components for Cloud.ru, Selectel, and Yandex Cloud, following Infrastructure as Code (IaC) practices.

## Overview

Set of reusable library of Terraform modules that simplifies infrastructure provisioning across different cloud platforms.

Each module is designed to manage a specific infrastructure component, such as:

- Virtual machines
- Networks and subnets
- Security groups
- Network interfaces
- Routing

The modules can be used independently or combined to build more complex infrastructure architectures.

## Supported Cloud Providers

| Cloud Provider | Terraform Provider | Available Modules |
|---|---|---|
| Cloud.ru | Cloud.ru Evolution | Network, Virtual Machine, Security Group |
| Selectel | OpenStack | Network, Virtual Machine, Security Group |
| Yandex Cloud | Yandex Cloud | Security Group |

## Available Modules

### Cloud.ru

| Module | Description |
|---|---|
| [cloudru-network](./cloudru-network) | Creates networks and subnets in Cloud.ru |
| [cloudru-security-group](./cloudru-security-group) | Creates security groups and manages traffic rules |
| [cloudru-vm](./cloudru-vm) | Provisions virtual machines with configurable disks and networking |

### Selectel

| Module | Description |
|---|---|
| [selectel-network](./selectel-network) | Creates OpenStack networks, subnets, and routers |
| [selectel-security-group](./selectel-security-group) | Creates security groups and ingress rules |
| [selectel-vm](./selectel-vm) | Provisions virtual machines with network ports and optional Floating IPs |

### Yandex Cloud

| Module | Description |
|---|---|
| [yc-security-group](./yc-security-group) | Creates VPC security groups and manages ingress and egress rules |

## Requirements

- Terraform >= 1.5.0
- Appropriate Terraform provider for the target cloud platform
- Valid cloud provider credentials
- Existing cloud resources required by individual modules

Provider configuration and authentication are managed in the root Terraform configuration rather than inside individual modules.

### Example: Selectel Virtual Machine

```hcl
module "ssh-sg" {
  source = "git::https://github.com/skoval67/tf-modules.git//selectel-security-group?ref=v0.1.0"

  name = "ssh-sg"
  ingress_rules = {
    ssh = {
      port_range_min   = "22"
      remote_ip_prefix = "1.2.3.4/32"
    }
  }
}

module "web-sg" {
  source = "git::https://github.com/skoval67/tf-modules.git//selectel-security-group?ref=v0.1.0"

  name = "web-sg"
  ingress_rules = {
    http  = { port_range_min = "80" }
    https = { port_range_min = "443" }
  }
}

resource "openstack_compute_flavor_v2" "small" {
  name  = "small"
  vcpus = 1
  ram   = 512
  disk  = 10
}

module "worker" {
  source = "git::https://github.com/skoval67/tf-modules.git//selectel-vm?ref=v0.1.0"

  vm_name    = "k8s-worker1"
  network_id = var.network_id
  subnet_id  = var.subnet_id
  flavor_id  = openstack_compute_flavor_v2.small.id

  security_group_ids = [module.ssh-sg.id, module.web-sg.id]

  assign_floating_ip = false
}
```

### Example: Cloud.ru Virtual Machine

```hcl
module "evo-subnet" {
  source = "git::https://github.com/skoval67/tf-modules.git//cloudru-network?ref=v0.1.0"

  project_id     = var.project_id
  vpc_id         = var.vpc_id
  name           = "evo-subnet"
  subnet_address = "192.168.10.0/24"
}

module "evo-sg" {
  source = "git::https://github.com/skoval67/tf-modules.git//cloudru-security-group?ref=v0.1.0"

  project_id = var.project_id
  name       = "evo-sg"
  ingress_rules = {
    ssh = {
      port_range       = "22:22"
      description      = "SSH доступ с разрешённого IP"
      remote_ip_prefix = var.my_ip
    }

    https = {
      port_range       = "443:443"
      description      = "HTTPS доступ отовсюду"
      remote_ip_prefix = "0.0.0.0/0"
    }

    http = {
      port_range       = "80:80"
      description      = "HTTP доступ отовсюду"
      remote_ip_prefix = "0.0.0.0/0"
    }
  }
}

module "evo-vm" {
  source = "git::https://github.com/skoval67/tf-modules.git//cloudru-vm?ref=v0.1.0"

  project_id        = var.project_id
  vm_name           = "evo-vm"
  disk_name         = "evo-vm-boot"
  subnet_id         = module.evo-subnet.id
  security_group_id = module.evo-sg.id
  options = {
    attach_external_ip = true
    image_id = var.image_id
    disk_size = 20
  }
  cloud_init_userdata = templatefile("${path.module}/users.yml.tpl", {
    ssh_public_key = file("~/.ssh/id_ed25519.pub")
    vm_name        = "evo-vm"
    admin_pass = "${var.admin_pass}"
  })
}
```

### Example: Yandex Cloud Security Group

```hcl
module "security_group" {
  source = "git::https://github.com/skoval67/tf-modules.git//yc-security-group?ref=v0.1.0"

  name       = "k8s-workers"
  network_id = var.network_id

  ingresses = [
    {
      protocol = "TCP"
      port     = 22
      cidr     = ["10.10.0.0/24"]
    }
  ]
}
```

Refer to individual module documentation for the complete list of supported input variables and configuration options.

