# Yandex Cloud Security Group Module

Terraform module for creating and managing VPC security groups in Yandex Cloud.

## Features

- Creates a Yandex Cloud VPC security group.
- Supports multiple ingress rules.
- Supports CIDR-based traffic filtering.
- Supports security group references.
- Supports predefined traffic targets.
- Supports individual ports and port ranges.
- Creates a default egress rule allowing outbound IPv4 traffic.

## Requirements

- Terraform >= 1.5.0
- Yandex Cloud Terraform Provider

The Yandex Cloud provider must be configured in the root module.

## Usage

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
    },
    {
      protocol = "TCP"
      from_port = 443
      to_port   = 443
      cidr      = ["0.0.0.0/0"]
    },
    {
      protocol = "ANY"
      predefined_target = "loadbalancer_healthchecks"
    }
  ]
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| name | string | Required | Security group name |
| network_id | string | Required | VPC network ID |
| ingresses | list(object) | `[]` | Incoming traffic rules |

### Ingress Rule Object

| Attribute | Type | Default | Description |
|---|---|---|---|
| protocol | string | `ANY` | IP protocol |
| cidr | list(string) | `[]` | Source CIDR blocks |
| sg_id | string | `""` | Source security group ID |
| port | number | `-1` | Single port |
| from_port | number | `-1` | First port in range |
| to_port | number | `-1` | Last port in range |
| predefined_target | string | `""` | Predefined traffic target |

## Default Egress Rule

The module creates an egress rule allowing outbound IPv4 traffic:

- Protocol: `ANY`
- Destination: `0.0.0.0/0`
- Port range: `1-65535`

This rule is currently defined directly in the module and cannot be customized through input variables.

## Notes

- The VPC network must exist before creating the security group.
- Ingress rules are created dynamically.
- The current implementation uses IPv4 CIDR blocks.
- At least one valid traffic source should be specified for each ingress rule.
- The module currently does not expose configurable egress rules.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//yc-security-group?ref=v0.1.0"
```