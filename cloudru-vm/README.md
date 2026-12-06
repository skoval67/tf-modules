# Cloud.ru Virtual Machine Module

Terraform module for provisioning virtual machines in Cloud.ru Evolution.

## Features

- Creates a virtual machine.
- Creates and attaches a boot disk.
- Creates a network interface.
- Attaches an existing subnet.
- Attaches an existing security group.
- Optionally allocates and attaches an external IP address.
- Supports cloud-init user data.
- Supports configurable VM flavor and disk parameters.

## Requirements

- Terraform >= 1.5.0
- Cloud.ru Evolution Terraform Provider

The provider must be configured in the root module.

## Usage

```hcl
module "vm" {
  source = "git::https://github.com/skoval67/tf-modules.git//cloudru-vm?ref=v0.1.0"

  project_id = var.project_id
  zone       = "ru.AZ-2"

  vm_name           = "k8s-worker1"
  subnet_id         = var.subnet_id
  security_group_id = var.security_group_id
  disk_name         = "k8s-worker1-boot"

  cloud_init_userdata = file("${path.module}/cloud-init.yaml")

  options = {
    flavor             = "gen-1-1"
    disk_size          = 30
    disk_type          = "HDD"
    bootable           = true
    attach_external_ip = false
    encrypted          = false
    readonly           = false
    shared             = false
    description        = "Kubernetes worker node"
  }
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| project_id | string | Required | Cloud.ru project ID |
| vm_name | string | Required | Virtual machine name |
| subnet_id | string | Required | Existing subnet ID |
| security_group_id | string | Required | Existing security group ID |
| disk_name | string | Required | Boot disk name |
| cloud_init_userdata | string | Required | Cloud-init configuration |
| zone | string | `ru.AZ-2` | Availability zone |
| options | object | `{}` | VM and disk options |

### Options

| Attribute | Type | Default | Description |
|---|---|---|---|
| flavor | string | `gen-1-1` | VM flavor |
| disk_size | number | `10` | Boot disk size |
| disk_type | string | `HDD` | Disk type |
| bootable | bool | `true` | Bootable disk |
| attach_external_ip | bool | `false` | Attach external IP |
| image_id | string | Debian 12 image ID | Source image ID |
| encrypted | bool | `false` | Enable disk encryption |
| readonly | bool | `false` | Read-only disk |
| shared | bool | `false` | Shared disk |
| description | string | `VM created by Terraform` | VM description |

## Cloud-init

Cloud-init configuration is provided as plain text and encoded with Base64 before being passed to the Cloud.ru VM resource.

Example:

```yaml
#cloud-config
package_update: true
packages:
  - curl
  - vim
```

## Notes

- The subnet and security group must exist before creating the VM.
- The module creates a boot disk and network interface.
- External IP allocation is optional.
- The default image ID corresponds to Debian 12; override it when using another image.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//cloudru-vm?ref=v0.1.0"
```