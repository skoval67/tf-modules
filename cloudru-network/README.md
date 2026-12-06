# Cloud.ru Network Module

Terraform module for creating a subnet in Cloud.ru Evolution.

## Features

- Creates a subnet in an existing VPC.
- Supports configurable availability zones.
- Supports routed network configuration.
- Allows configuring DNS servers.
- Supports default subnet configuration.

## Requirements

- Terraform >= 1.5.0
- Cloud.ru Evolution Terraform Provider

The Cloud.ru provider must be configured in the root module.

## Usage

```hcl
module "network" {
  source = "git::https://github.com/skoval67/tf-modules.git//cloudru-network?ref=v0.1.0"

  project_id     = var.project_id
  vpc_id         = var.vpc_id
  name           = "k8s-network"
  subnet_address = "10.10.0.0/24"
  zone           = "ru.AZ-2"

  options = {
    routed_network = true
    default        = true
    dns_servers    = ["8.8.8.8", "8.8.4.4"]
  }
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| project_id | string | Required | Cloud.ru project ID |
| vpc_id | string | Required | Existing VPC ID |
| name | string | Required | Subnet name |
| subnet_address | string | Required | Subnet CIDR |
| zone | string | `ru.AZ-2` | Availability zone |
| options.routed_network | bool | `true` | Enable routed network |
| options.default | bool | `true` | Mark subnet as default |
| options.dns_servers | list(string) | `["8.8.4.4", "8.8.8.8"]` | DNS servers |

## Notes

- The VPC must exist before creating the subnet.
- The module does not create a VPC.
- The Cloud.ru provider configuration is managed by the root module.

## Versioning

Use Git tags to pin module versions:

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//cloudru-network?ref=v0.1.0"
```