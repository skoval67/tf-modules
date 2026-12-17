# MWS Virtual Machine Module

Terraform module for provisioning virtual machines in MWS Cloud.

## Features

- Creates a virtual machine in MWS Cloud.
- Creates and attaches virtual machine disks.
- Supports multiple disks with configurable disk types, IOPS and sizes.
- Allows specifying a custom image for each disk.
- Requires exactly one boot disk.
- Creates a primary network address in an existing VPC subnet.
- Optionally allocates an external IP address and configures one-to-one NAT.
- Supports cloud-init user data.
- Supports custom VM types and availability zones.
- Supports service account assignment.
- Supports VM display name and description.
- Validates that the VM zone belongs to the same region as the subnet.
- Supports IP forwarding configuration.

## Requirements

- Terraform >= 1.3.0
- MWS Terraform Provider

The MWS provider must be configured in the root module with the appropriate credentials and project settings.

## Usage

```hcl
data "mws_compute_image" "debian-12" {
  image   = "mws-debian-12-v20260916"
  project = "mws-debian"
}

module "srvr1" {
  source = "git::https://github.com/skoval67/tf-modules.git//mws-vm?ref=v0.1.0"

  vm_name = "srvr1"
  network = module.Network1.network
  subnet  = module.Network1.subnets.subnet1
  cloud_init_userdata = templatefile("${path.module}/users.yml.tpl", {
    ssh_public_key = file("~/.ssh/id_ed25519.pub")
    vm_name        = "srvr1"
    admin_pass     = var.admin_pass
  })

  disks = {
    boot = {
      name     = "boot"
      boot     = true
      image_id = data.mws_compute_image.debian-12.metadata.id
    }
  }

  options = {
    description        = "app"
    assign_external_ip = true
  }
}

module "srvr2" {
  source = "git::https://github.com/skoval67/tf-modules.git//mws-vm?ref=v0.1.0"

  vm_name = "srvr2"
  network = module.Network1.network
  subnet  = module.Network1.subnets.subnet2

  disks = {
    boot = {
      name     = "boot"
      boot     = true
      image_id = data.mws_compute_image.debian-12.metadata.id
    }
    data = {
      name = "data"
    }
  }

  cloud_init_userdata = templatefile("${path.module}/users.yml.tpl", {
    ssh_public_key = file("~/.ssh/id_ed25519.pub")
    vm_name        = "srvr2"
    admin_pass     = var.admin_pass
  })

  options = {
    zone            = "ru-siberia1-a"
    service_account = "iam/projects/project-name/serviceAccounts/sa-sezzip"
    description = "app"
  }
}
```

The example provisions two virtual machines (`srvr1` and `srvr2`) in an existing MWS VPC network using the `mws-vm` module.

The configuration includes:

- **Debian 12 image** — retrieves the Debian 12 image from the `mws-debian` project using the `mws_compute_image` data source.
- **Two virtual machines** — creates `srvr1` and `srvr2` in separate subnets (`subnet1` and `subnet2`) of the same VPC network.
- **Boot disks** — creates a boot disk for each VM using the retrieved Debian 12 image.
- **Data disks** — provisions an additional data disk for `srvr2` VM.
- **Cloud-init configuration** — configures the VMs using a shared `users.yml.tpl` template. The template receives the SSH public key, VM hostname and administrator password.
- **VM configuration** — Assigns the app description to both virtual machines. The Ansible dynamic inventory script uses this value as a grouping label. The second VM additionally uses a specific availability zone (`ru-siberia1-a`) and service account.

#### Ansible Inventory Integration

The `description` field is also used as a logical grouping label by the Ansible dynamic inventory script.

In this example, both virtual machines have:

```hcl
description = "app"
```

The inventory script uses this value to group the discovered hosts under the corresponding `app` group. This allows both VMs to be targeted together in Ansible playbooks:

```yaml
- name: Configure application servers
  hosts: app
  become: true
  tasks:
    - name: Check connectivity
      ansible.builtin.ping:
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| `vm_name` | `string` | Required | Virtual machine name |
| `network` | `string` | Required | VPC network ID |
| `subnet` | `object` | Required | Subnet information (`id`, `region`, `name`, `cidr`) |
| `disks` | `map(object)` | Required | Map of virtual machine disks |
| `cloud_init_userdata` | `string` | `null` | Cloud-init user data |
| `options` | `object` | `{}` | Virtual machine configuration options |
| `project` | MWS Cloud project ID. Specifies the project in which the module resources will be created. If not specified, the default project configured in the provider is used. | `string` | `null` | no |

### Disk Configuration

Each disk in the `disks` map supports the following attributes:

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | Required | Disk name |
| `boot` | `bool` | `false` | Marks the disk as a boot disk |
| `type` | `string` | `diskTypes/nbs-pl2` | Disk type |
| `iops` | `number` | `1000` | Disk IOPS |
| `size` | `string` | `10GB` | Disk size |
| `image_id` | `string` | `null` | Image ID used to create the disk |

The module validates that:

- Exactly one disk has `boot = true`.
- The boot disk has a non-empty `image_id`.
- Disk names are unique.

### VM Options

The `options` object supports the following attributes:

| Name | Type | Default | Description |
|---|---|---|---|
| `vm_type` | `string` | `base-2-4` | Virtual machine type |
| `zone` | `string` | `ru-central1-a` | Availability zone |
| `power` | `string` | `ON` | VM power state |
| `graceful_shutdown_timeout` | `string` | `30s` | Graceful shutdown timeout |
| `local_domain` | `string` | `local` | Local domain name |
| `ip_forwarding` | `bool` | `false` | Enables IP forwarding |
| `service_account` | `string` | `null` | Service account ID |
| `display_name` | `string` | `null` | Display name |
| `description` | `string` | `null` | VM description |
| `assign_external_ip` | `bool` | `false` | Allocates an external IP address and configures one-to-one NAT |

## Cloud-init

The module passes cloud-init user data to the virtual machine through OS metadata.

Example:

```yaml
#cloud-config
package_update: true
packages:
  - curl
  - vim

users:
  - name: admin
    groups: sudo
    shell: /bin/bash
    sudo: ALL=(ALL) NOPASSWD:ALL
```

Pass the configuration using:

```hcl
cloud_init_userdata = file("${path.module}/cloud-init.yaml")
```

If `cloud_init_userdata` is `null`, no user-data attribute is added to the VM metadata.

## Networking

The module uses an existing VPC network and subnet.

It creates:
- A primary private IP address in the specified subnet.
- A network interface attached to the VM.
- An external IP address and one-to-one NAT association when `assign_external_ip = true`.

By default, external IP assignment is disabled.

The `subnet` variable accepts an object containing the subnet ID, region, name and CIDR. This allows passing subnet information directly from the output of the `mws-network` module.

The module validates that the selected VM availability zone belongs to the same region as the subnet.

## Notes

- The VPC network and subnet must exist before creating the VM.
- The subnet must belong to the same region as the selected VM zone.
- Exactly one boot disk must be specified.
- The boot disk must have a valid `image_id`.
- Disk names must be unique.
- Optionally the module can create an external IP address and configures one-to-one NAT for the primary network interface.
- The module does not create VPC networks or subnets.
- The selected VM type, disk type and image must be available in the target region.
- Ensure that the MWS project has sufficient quotas for the selected VM type and disks.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//mws-vm?ref=v0.1.0"
```