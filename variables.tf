variable "location" {
  type        = string
  description = "Azure Region for the deployment"
  default     = "westeurope"
}

variable "rg_name" {
  type        = string
  description = "Name of the Resource Group"
  default     = "rg-forced-tunneling-demo"
}

variable "hub_vnet_cidr" {
  type        = list(string)
  description = "CIDR block for the Hub VNet"
  default     = ["10.0.0.0/16"]
}

variable "spoke_vnet_cidr" {
  type        = list(string)
  description = "CIDR block for the Spoke VNet"
  default     = ["10.1.0.0/16"]
}

variable "fw_subnet_cidr" {
  type        = list(string)
  description = "CIDR block for AzureFirewallSubnet"
  default     = ["10.0.1.0/26"]
}

variable "spoke_subnets" {
  type = map(object({
    address_prefixes = list(string)
  }))
  description = "Workload subnets to create in the Spoke VNet, each bound to the forced-tunneling route table. Keyed by subnet name."
  default = {
    workload = { address_prefixes = ["10.1.1.0/24"] }
  }
}

variable "environment" {
  type        = string
  description = "The environment name (e.g., dev, test, prod)."
  default     = "dev"
}

variable "tags" {
  type        = map(string)
  description = "Standard tags to apply to all resources."
  default     = {}
}

variable "windows_update_fqdns" {
  type        = list(string)
  description = "Destination FQDNs of the allow-windows-updates application rule (HTTP/HTTPS from the spoke subnets). The default is unchanged from 0.2.x and includes *.microsoft.com, which covers far more than Windows Update. Set a narrower list for production, see README."
  default = [
    "*.download.windowsupdate.com",
    "*.microsoft.com",
    "*.windowsupdate.com"
  ]

  validation {
    condition     = length(var.windows_update_fqdns) > 0
    error_message = "windows_update_fqdns must contain at least one FQDN."
  }
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Resource ID of a Log Analytics workspace. When set, the module creates a diagnostic setting that sends all Azure Firewall resource logs to it (resource-specific tables). Default null: no diagnostic setting, the firewall filters but keeps no record of it."
  default     = null
}
