provider "azurerm" {
  features {}
}

# Workspace for the firewall logs. Leave log_analytics_workspace_id unset on
# the module and the firewall keeps no record of what it allowed or dropped.
resource "azurerm_resource_group" "logs" {
  name     = "rg-forced-tunneling-logs"
  location = "westeurope"
}

resource "azurerm_log_analytics_workspace" "logs" {
  name                = "log-forced-tunneling-demo"
  location            = azurerm_resource_group.logs.location
  resource_group_name = azurerm_resource_group.logs.name
  sku                 = "PerGB2018"
  retention_in_days   = 90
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

  log_analytics_workspace_id = azurerm_log_analytics_workspace.logs.id

  # Narrower than the module default, which still contains *.microsoft.com.
  windows_update_fqdns = [
    "*.download.windowsupdate.com",
    "*.windowsupdate.com",
  ]

  tags = {
    environment = "demo"
    managed_by  = "terraform"
  }
}
