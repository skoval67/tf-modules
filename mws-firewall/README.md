# MWS Firewall Terraform Module

Terraform module for managing VPC firewall rules in **MWS Cloud Platform**.

The module creates one `mws_vpc_firewall_rule` resource for each entry in the `rules` map. It allows you to define traffic filtering rules for a VPC network, including traffic direction, action, source and destination CIDRs, protocols, ports, priority, and activation state.

## Features

- Create multiple firewall rules using a single module.
- Configure ingress and egress traffic.
- Allow or deny network traffic.
- Define source and destination CIDR ranges.
- Configure protocols and ports.
- Set rule priority.
- Enable or disable individual rules.
- Customize display names.

## Usage

```hcl
module "firewall" {
  source = "git::https://github.com/skoval67/tf-modules.git//mws-firewall?ref=v0.1.0"

  network = module.Network1.network
  rules = {
    web = {
      dest  = ["${module.srvr1.internal_ip}/32", "${module.srvr2.internal_ip}/32"]
      ports = ["ICMP", "TCP:80", "TCP:443"]
    }
    ssh = {
      source = ["176.205.1.0/24"]
      dest   = [module.Network1.subnets.subnet1.cidr, module.Network1.subnets.subnet2.cidr]
      ports  = ["ICMP", "TCP:22"]
    }
  }
}
```

The example creates two ingress rules:
- SSH access from a specific external IP subnet.
- Web access from any IPv4 address.


## Requirements

| Name | Version |
|---|---|
| Terraform | Compatible with the MWS provider version used by the root configuration |
| Provider | `mws-cloud/mws` |

The MWS provider must be configured in the root module.

## Input Variables

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `network` | ID of the VPC network | `string` | — | yes |
| `rules` | Map of firewall rules | `map(object(...))` | — | yes |
| `project` | MWS Cloud project ID. Specifies the project in which the module resources will be created. If not specified, the default project configured in the provider is used. | `string` | `null` | no |

### Firewall rule attributes

Each entry in `rules` supports the following attributes:

| Name | Description | Type | Default | Required |
|---|---|---|---|---|
| `dest` | Destination IPv4 CIDR ranges | `list(string)` | — | yes |
| `ports` | Protocols and destination ports, e.g. `TCP:22` | `list(string)` | — | yes |
| `display_name` | Human-readable rule name | `string` | `null` | no |
| `priority` | Rule priority; lower values have higher priority | `number` | `1000` | no |
| `direction` | Traffic direction: `INGRESS` or `EGRESS` | `string` | `INGRESS` | no |
| `action` | Traffic action: `ALLOW` or `DENY` | `string` | `ALLOW` | no |
| `source` | Source IPv4 CIDR ranges | `list(string)` | `["0.0.0.0/0"]` | no |
| `active` | Whether the rule is active | `bool` | `true` | no |

The map key is used as the firewall rule name.

## Important Notes

- Firewall rules are created within the VPC network specified by `network`.
- Both `source` and `dest` accept IPv4 CIDR ranges.
- `ports` specifies protocols and destination ports. For example, `TCP:22` allows SSH traffic.
- Lower priority values take precedence over higher values.
- The default source is `0.0.0.0/0`. For production environments, explicitly define trusted source CIDRs whenever possible.
- The default action is `ALLOW`. Use `DENY` when you need to block matching traffic.
- Rules are active immediately after creation by default.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//mws-firewall?ref=v0.1.0"
```