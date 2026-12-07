# MWS Network Module

Terraform module for creating VPC networks and subnets in MWS Cloud.

## Features

- Creates a VPC network.
- Creates multiple subnets using `for_each`.
- Supports subnet configuration in different regions.
- Supports custom CIDR blocks.
- Supports DHCP configuration.
- Allows custom domain names.
- Supports custom DNS and NTP servers.
- Validates that subnet names are unique.

## Requirements

- Terraform >= 1.3.0
- MWS Terraform Provider

The MWS provider must be configured in the root module with the appropriate credentials and project settings.

## Usage

```hcl
module "Network1" {
  source = "git::https://github.com/skoval67/tf-modules.git//mws-network?ref=v0.1.0"

  name = "k8s-network"

  subnets = {
    subnet1 = {
      name    = "k8s-workers"
      address = "10.10.1.0/24"
      region  = "ru-siberia1"

      dhcp_options = {
        domain_name         = "example.com"
        domain_name_servers = ["10.10.1.2", "10.10.1.3"]
        ntp_servers         = ["10.10.1.10"]
      }
    }

    subnet2 = {
      name    = "k8s-services"
      address = "10.10.2.0/24"
    }
  }
}
```

## Input Variables

| Name | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | Required | VPC network name |
| `subnets` | `map(object)` | Required | Map of subnet definitions |
| `project` | MWS Cloud project ID. Specifies the project in which the module resources will be created. If not specified, the default project configured in the provider is used. | `string` | `null` | no |

### Subnet Object

| Attribute | Type | Default | Description |
|---|---|---|---|
| `name` | `string` | Required | Subnet name |
| `address` | `string` | Required | Subnet CIDR block |
| `region` | `string` | `ru-central1` | MWS region where the subnet is created |
| `dhcp_options` | `object` | `null` | DHCP configuration |

### DHCP Options

The `dhcp_options` object supports the following attributes:

| Attribute | Type | Default | Description |
|---|---|---|---|
| `domain_name` | `string` | `null` | Domain name distributed through DHCP |
| `domain_name_servers` | `list(string)` | `null` | DNS server addresses |
| `ntp_servers` | `list(string)` | `null` | NTP server addresses |

Subnet names must be unique within the module configuration.

## Notes

- The module creates one VPC network.
- Multiple subnets can be created in a single module invocation.
- Each subnet can be assigned to a specific MWS region.
- The default subnet region is `ru-central1`.
- DHCP options are optional.
- If `dhcp_options` is not specified, the module does not explicitly configure DHCP options for the subnet.
- The module does not create virtual machines, firewalls or other network resources.

## Versioning

```hcl
source = "git::https://github.com/skoval67/tf-modules.git//mws-network?ref=v0.1.0"
```