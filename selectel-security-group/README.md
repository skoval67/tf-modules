# Selectel Security Group Module

Terraform module for creating OpenStack security groups and ingress rules in Selectel Cloud.

## Features

- Creates an OpenStack security group.
- Supports multiple ingress rules.
- Supports IPv4 and IPv6 ethertypes.
- Supports TCP, UDP, ICMP and other OpenStack-supported protocols.
- Supports individual ports and port ranges.
- Uses `for_each` for rule management.

## Requirements

- Terraform >= 1.5.0
- OpenStack Terraform Provider

The OpenStack provider must be configured in the root module.

## Usage

```hcl
module "security_group" {
  source = "git::https://github.com/skoval67/tf-modules.git//selectel-security-group?ref=v0.1.0"

  name = "k8s-workers"

  ingress_rules = {
    ssh = {
      port_range_min   = 22
      remote_ip_prefix = "10.10.0.0/24"
    }

    https = {
      port_range_min   = 443
    }

    icmp = {
      protocol         = "icmp"
      port_range_min   = -1
      remote_ip_prefix = "10.10.0.0/24"
    }
  }
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| name | string | Required | Security group name |
| ingress_rules | map(object) | Required | Incoming traffic rules |
| region | string | `null` | The region in which to obtain the V2 Networking client. If omitted, the region argument of the provider is used. |

### Ingress Rule Object

| Attribute | Type | Default | Description |
|---|---|---|---|
| ethertype | string | `IPv4` | Ethernet type |
| protocol | string | `tcp` | IP protocol |
| port_range_min | number | Required | Minimum port |
| port_range_max | number | Same as minimum | Maximum port |
| remote_ip_prefix | string | `0.0.0.0/0` | Remote CIDR |

## Notes

- The current implementation creates ingress rules only.
- Egress rules are not explicitly managed by this module.
- OpenStack security group defaults and provider behavior apply to unspecified rules.
- Rule identifiers are defined by map keys.
- Use restrictive CIDR ranges whenever possible.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//selectel-security-group?ref=v0.1.0"
```