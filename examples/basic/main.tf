provider "azurerm" {
  features {}
}

module "forced_tunneling" {
  source = "../../"

  environment     = "demo"
  rg_name         = "rg-forced-tunneling"
  location        = "westeurope"
  hub_vnet_cidr   = ["10.0.0.0/16"]
  spoke_vnet_cidr = ["10.1.0.0/16"]
  fw_subnet_cidr  = ["10.0.1.0/26"]

  spoke_subnets = {
    workload = { address_prefixes = ["10.1.1.0/24"] }
    data     = { address_prefixes = ["10.1.2.0/24"] }
  }

  tags = {
    environment = "demo"
    managed_by  = "terraform"
  }
}
