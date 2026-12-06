# Cloud.ru Security Group Module

Terraform module for creating and managing security groups in Cloud.ru Evolution.

## Features

- Creates a security group.
- Supports multiple ingress rules.
- Supports multiple egress rules.
- Uses `for_each` for managing security group rules.
- Supports configurable protocols, ports and remote CIDR ranges.

## Requirements

- Terraform >= 1.5.0
- Cloud.ru Evolution Terraform Provider

The provider must be configured in the root module.

## Usage

```hcl
module "security_group" {
  source = "git::https://github.com/skoval67/tf-modules.git//cloudru-security_group?ref=v0.1.0"

  project_id = var.project_id
  name       = "k8s-workers"
  zone       = "ru.AZ-2"

  ingress_rules = {
    ssh = {
      port_range       = "22"
      description      = "SSH access"
      remote_ip_prefix = "10.10.0.0/24"
    }

    https = {
      port_range       = "443"
      description      = "HTTPS access"
      remote_ip_prefix = "0.0.0.0/0"
      ip_protocol      = "IP_PROTOCOL_TCP"
    }
  }

  egress_rules = {
    all = {
      port_range       = "any"
      description      = "Allow all outbound traffic"
      remote_ip_prefix = "0.0.0.0/0"
      ip_protocol      = "IP_PROTOCOL_ANY"
    }
  }
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| project_id | string | Required | Cloud.ru project ID |
| name | string | Required | Security group name |
| zone | string | `ru.AZ-2` | Availability zone |
| ingress_rules | map(object) | Required | Incoming traffic rules |
| egress_rules | map(object) | See below | Outgoing traffic rules |

### Rule Object

| Attribute | Type | Default | Description |
|---|---|---|---|
| port_range | string | Required | Port or port range |
| description | string | Required | Rule description |
| remote_ip_prefix | string | Required | Remote IPv4 CIDR |
| ip_protocol | string | `IP_PROTOCOL_TCP` | IP protocol |

### Default Egress Rules

By default, the module allows all outbound IPv4 traffic:

- Protocol: `IP_PROTOCOL_ANY`
- Port range: `any`
- Destination: `0.0.0.0/0`

Override `egress_rules` to define custom outbound traffic policies.

## Notes

- Ingress and egress rules are managed independently.
- Rule identifiers are defined by map keys.
- The module currently manages IPv4 rules.

## Versioning

Pin the module to a Git tag:

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//cloudru-security_group?ref=v0.1.0"
```