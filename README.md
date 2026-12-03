# Azure Firewall: Forced Tunneling (Cycle Error Fix)

[![Terraform Registry](https://img.shields.io/badge/registry-dwoitzik%2Ffirewall--forced--tunneling-844FBA?logo=terraform)](https://registry.terraform.io/modules/dwoitzik/firewall-forced-tunneling/azurerm/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE.txt)
[![CI](https://github.com/dwoitzik/terraform-azurerm-firewall-forced-tunneling/actions/workflows/tf-linter.yml/badge.svg)](https://github.com/dwoitzik/terraform-azurerm-firewall-forced-tunneling/actions/workflows/tf-linter.yml)

> **Status: v0.1.0, pre-1.0.** CI runs `terraform fmt`, `validate`, and `tflint` on every push, but this has never been through `terraform plan`/`apply` against a real Azure subscription. That proves syntax, not that it works. The multi-spoke `for_each` subnet binding in particular (`main.tf`, `routing.tf`) is brand new and has zero real-world runs behind it. Reaching 1.0 needs a real plan-and-apply pass, which needs the operator (an Azure subscription, credentials, and someone watching the apply).

A minimal, targeted Infrastructure as Code (IaC) template demonstrating how to implement Azure Firewall Forced Tunneling (`0.0.0.0/0`) while completely avoiding the infamous **Terraform Circular Dependency (Cycle Error)**.

When assigning a Route Table to a Spoke Subnet that points to an Azure Firewall's private IP, Terraform often deadlocks because it cannot resolve the dependency graph. This repository provides the clean, functional baseline to break that loop.

```text
                        ┌──────────────────────────┐
                        │        vnet-hub          │
                        │   [ Azure Firewall ]     │
                        │      (10.0.1.4)          │
                        └────────────▲─────────────┘
                                     │
                         0.0.0.0/0 (Next Hop: NVA)
                                     │
                        ┌────────────┴─────────────┐
                        │        vnet-spoke        │
                        │     [ Route Table ]      │
                        └──────────────────────────┘
```

## Features

- **Cycle Error Resolution**: Code structured to naturally resolve the UDR vs. Firewall IP dependency graph.
- **Forced Tunneling UDR**: Standard `0.0.0.0/0` route pointing to the Virtual Appliance.
- **KMS & Azure AD Bypasses**: Pre-built UDRs (all three Azure KMS IPs plus Entra ID) so Windows activation and Entra ID auth keep working under forced tunneling.
- **Dynamic IP Groups**: Spoke CIDRs feed an `azurerm_ip_group`, so firewall policy rules scale without hardcoding IPs.
- **FQDN Application Policies**: Pre-configured rule collection for Windows Update and core Microsoft endpoints, ready to extend.
- **Parametrized Inputs**: Clean `variables.tf` to avoid hardcoded environments.

## Prerequisites

- Terraform `>= 1.5.0`
- Azure CLI (`az login`)
- An active Azure Subscription

## Usage

The module does not configure a provider. Supply the `azurerm` provider in the calling configuration:

```hcl
provider "azurerm" {
  features {}
}

module "forced_tunneling" {
  source  = "dwoitzik/firewall-forced-tunneling/azurerm"
  version = "~> 0.2"

  environment     = "demo"
  rg_name         = "rg-forced-tunneling"
  location        = "westeurope"
  hub_vnet_cidr   = ["10.0.0.0/16"]
  spoke_vnet_cidr = ["10.1.0.0/16"]

  spoke_subnets = {
    workload = { address_prefixes = ["10.1.1.0/24"] }
  }
}
```

A complete, runnable configuration lives in [`examples/basic`](examples/basic):

```bash
cd examples/basic
terraform init
terraform plan
# Only apply if you want to incur Azure Firewall costs (~$1.25/hour)
# terraform apply
```

## Upgrading from 0.1.x

- The module moved from the `terraform/` subdirectory to the repository root. Callers that used a Git source with `//terraform` drop that suffix, or switch to the registry source above.
- The module no longer contains a `provider "azurerm"` block. The calling configuration now declares `provider "azurerm" { features {} }` itself (see Usage).
- Resource addresses inside the module are unchanged, so existing state needs no `moved` blocks.

## Repository Structure

```text
.
├── main.tf                    # Base Network, Firewall & Route Table logic
├── policies.tf                # Firewall Policy & FQDN rule collections
├── ip_groups.tf               # Dynamic IP Group for spoke CIDRs
├── routing.tf                 # Forced-tunneling UDR + KMS/Azure AD bypasses
├── versions.tf                # Terraform and provider version constraints
├── variables.tf               # Input variable definitions
├── outputs.tf                 # AFW Private/Public IP & UDR IDs
├── examples/basic/            # Runnable example that calls the module
└── README.md
```

## Known Limitations

Forced tunneling still means every packet leaving a spoke subnet hits this firewall. That's the point, but it's also a single point of failure and a real cost (~$1.25/hour for the firewall itself). The KMS and Azure AD bypasses cover the two most common lockout scenarios; if you add other PaaS services behind this firewall, check whether they need their own bypass route or an FQDN rule before relying on it in production.

---

## Write-up

Read the full technical breakdown (cycle error root cause, KMS and Azure AD bypass routes, dynamic IP Group design):

**[Azure Firewall Forced Tunneling: Solving the Cycle Error →](https://woitzik.dev/blog/azure-firewall-cycle-error/)**

---

## Inputs, outputs and resources

Generated with [terraform-docs](https://terraform-docs.io) from `.terraform-docs.yml` (`terraform-docs .`).

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 3.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 3.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_firewall.fw](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall) | resource |
| [azurerm_firewall_policy.base_policy](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy) | resource |
| [azurerm_firewall_policy_rule_collection_group.app_rules](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/firewall_policy_rule_collection_group) | resource |
| [azurerm_ip_group.spokes](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/ip_group) | resource |
| [azurerm_public_ip.fw_pip](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/public_ip) | resource |
| [azurerm_resource_group.rg](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/resource_group) | resource |
| [azurerm_route_table.spoke_udr](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/route_table) | resource |
| [azurerm_subnet.fw_subnet](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet.spoke_workload](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet_route_table_association.spoke_binding](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_route_table_association) | resource |
| [azurerm_virtual_network.hub](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |
| [azurerm_virtual_network.spoke](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |
| [azurerm_virtual_network_peering.hub_to_spoke](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network_peering) | resource |
| [azurerm_virtual_network_peering.spoke_to_hub](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network_peering) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_environment"></a> [environment](#input\_environment) | The environment name (e.g., dev, test, prod). | `string` | `"dev"` | no |
| <a name="input_fw_subnet_cidr"></a> [fw\_subnet\_cidr](#input\_fw\_subnet\_cidr) | CIDR block for AzureFirewallSubnet | `list(string)` | <pre>[<br/>  "10.0.1.0/26"<br/>]</pre> | no |
| <a name="input_hub_vnet_cidr"></a> [hub\_vnet\_cidr](#input\_hub\_vnet\_cidr) | CIDR block for the Hub VNet | `list(string)` | <pre>[<br/>  "10.0.0.0/16"<br/>]</pre> | no |
| <a name="input_location"></a> [location](#input\_location) | Azure Region for the deployment | `string` | `"westeurope"` | no |
| <a name="input_rg_name"></a> [rg\_name](#input\_rg\_name) | Name of the Resource Group | `string` | `"rg-forced-tunneling-demo"` | no |
| <a name="input_spoke_subnets"></a> [spoke\_subnets](#input\_spoke\_subnets) | Workload subnets to create in the Spoke VNet, each bound to the forced-tunneling route table. Keyed by subnet name. | <pre>map(object({<br/>    address_prefixes = list(string)<br/>  }))</pre> | <pre>{<br/>  "workload": {<br/>    "address_prefixes": [<br/>      "10.1.1.0/24"<br/>    ]<br/>  }<br/>}</pre> | no |
| <a name="input_spoke_vnet_cidr"></a> [spoke\_vnet\_cidr](#input\_spoke\_vnet\_cidr) | CIDR block for the Spoke VNet | `list(string)` | <pre>[<br/>  "10.1.0.0/16"<br/>]</pre> | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Standard tags to apply to all resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_firewall_private_ip"></a> [firewall\_private\_ip](#output\_firewall\_private\_ip) | The private IP address of the Azure Firewall. |
| <a name="output_firewall_public_ip"></a> [firewall\_public\_ip](#output\_firewall\_public\_ip) | The public IP address of the Azure Firewall. |
| <a name="output_hub_vnet_id"></a> [hub\_vnet\_id](#output\_hub\_vnet\_id) | The ID of the Hub Virtual Network |
| <a name="output_route_table_id"></a> [route\_table\_id](#output\_route\_table\_id) | The ID of the Forced Tunneling Route Table (includes the KMS/Azure AD bypasses). |
| <a name="output_spoke_vnet_id"></a> [spoke\_vnet\_id](#output\_spoke\_vnet\_id) | The ID of the Spoke Virtual Network |
<!-- END_TF_DOCS -->

---

## License

MIT. Free to use, modify, and distribute.

*Built by [David Woitzik](https://woitzik.dev) · [LinkedIn](https://linkedin.com/in/david-woitzik)*
