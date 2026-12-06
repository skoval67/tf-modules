# Selectel Virtual Machine Module

Terraform module for provisioning virtual machines in Selectel Cloud using the OpenStack provider.

## Features

- Creates an OpenStack virtual machine.
- Creates a network port.
- Attaches the VM to an existing network and subnet.
- Supports multiple security groups.
- Supports VM tags.
- Supports cloud-init user data.
- Optionally allocates and associates a Floating IP.
- Supports custom VM images and flavors.

## Requirements

- Terraform >= 1.5.0
- OpenStack Terraform Provider

The OpenStack provider must be configured in the root module with the appropriate Selectel credentials and region.

## Usage

```hcl
module "vm" {
  source = "git::https://github.com/skoval67/tf-modules.git//selectel-vm?ref=v0.1.0"

  vm_name     = "k8s-worker1"
  network_id  = var.network_id
  subnet_id   = var.subnet_id
  flavor_id   = var.flavor_id

  security_group_ids = [
    var.security_group_id
  ]

  image_name = "Debian 13 (Trixie) 64-bit"

  cloud_init_userdata = file("${path.module}/cloud-init.yaml")

  vm_tags = [
    "kubernetes",
    "worker",
    "production"
  ]

  assign_floating_ip = false
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| vm_name | string | Required | Virtual machine name |
| network_id | string | Required | Existing network ID |
| subnet_id | string | Required | Existing subnet ID |
| flavor_id | string | Required | OpenStack flavor ID |
| security_group_ids | list(string) | `[]` | Security group IDs |
| image_name | string | `Debian 13 (Trixie) 64-bit` | Image name |
| cloud_init_userdata | string | `null` | Cloud-init user data |
| vm_tags | set(string) | `[]` | VM tags |
| assign_floating_ip | bool | `true` | Allocate and associate Floating IP |
| floating_ip_pool | string | `external-network` | Floating IP pool |

## Cloud-init

The module passes cloud-init user data directly to the OpenStack compute instance resource.

Example:

```yaml
#cloud-config
package_update: true
packages:
  - curl
  - vim
```

## Networking

The module creates a network port attached to the specified network and subnet.

Security groups are assigned to the port.

When `assign_floating_ip` is enabled, the module allocates a Floating IP from the specified pool and associates it with the port.

## Notes

- The network and subnet must exist before creating the VM.
- The selected image and flavor must be available in the configured region.
- Floating IP allocation is enabled by default in the current implementation.
- Set `assign_floating_ip = false` for private-only instances.
- The module does not create networks or security groups.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//selectel-vm?ref=v0.1.0"
```