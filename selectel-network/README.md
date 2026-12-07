# Selectel Network Module

Terraform module for creating private networks, subnets and an external router in Selectel Cloud.

## Features

- Creates an OpenStack network.
- Creates multiple subnets using `for_each`.
- Supports IPv4 and IPv6 subnet configuration.
- Supports DHCP configuration.
- Allows custom DNS servers.
- Creates an external router.
- Connects all created subnets to the router.

## Requirements

- Terraform >= 1.5.0
- OpenStack Terraform Provider

The OpenStack provider must be configured in the root module with the appropriate Selectel credentials and region.

## Usage

```hcl
module "network" {
  source = "git::https://github.com/skoval67/tf-modules.git//selectel-network?ref=v0.1.0"

  network_name       = "k8s-network"
  external_network_id = var.external_network_id

  subnets = {
    workers = {
      name            = "k8s-workers"
      cidr            = "10.10.1.0/24"
      dns_nameservers = ["10.10.1.2", "10.10.1.3"]
    }

    services = {
      name            = "k8s-services"
      cidr            = "10.10.2.0/24"
      dns_nameservers = ["10.10.2.2", "10.10.2.3"]
    }
  }
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| network_name | string | Required | Network name |
| external | bool | `true` | Specifies whether the network resource has the external routing facility |
| subnets | map(object) | Required | Subnet definitions |
| admin_state_up | bool | `true` | Administrative state of the network |
| region | string | `null` | The region in which to obtain the V2 Networking client. If omitted, the region argument of the provider is used. |

### Subnet Object

| Attribute | Type | Default | Description |
|---|---|---|---|
| name | string | Required | Subnet name |
| cidr | string | Required | Subnet CIDR |
| ip_version | number | `4` | IP version |
| enable_dhcp | bool | `true` | Enable DHCP |
| dns_nameservers | list(string) | `["8.8.8.8", "1.1.1.1"]` | DNS servers |

## Notes

- The module creates one OpenStack network.
- Multiple subnets can be created in a single module invocation.
- A router is always created by the current implementation.
- All created subnets are connected to the router.
- The external network must already exist.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//selectel-network?ref=v0.1.0"
```