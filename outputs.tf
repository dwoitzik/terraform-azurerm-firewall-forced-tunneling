output "hub_vnet_id" {
  description = "The ID of the Hub Virtual Network"
  value       = azurerm_virtual_network.hub.id
}

output "spoke_vnet_id" {
  description = "The ID of the Spoke Virtual Network"
  value       = azurerm_virtual_network.spoke.id
}

output "firewall_private_ip" {
  description = "The private IP address of the Azure Firewall."
  value       = azurerm_firewall.fw.ip_configuration[0].private_ip_address
}

output "firewall_public_ip" {
  description = "The public IP address of the Azure Firewall."
  value       = azurerm_public_ip.fw_pip.ip_address
}

output "route_table_id" {
  description = "The ID of the Forced Tunneling Route Table (includes the KMS/Azure AD bypasses)."
  value       = azurerm_route_table.spoke_udr.id
}

output "firewall_id" {
  description = "The resource ID of the Azure Firewall."
  value       = azurerm_firewall.fw.id
}

output "diagnostic_setting_id" {
  description = "The ID of the firewall diagnostic setting, or null when log_analytics_workspace_id is not set."
  value       = try(azurerm_monitor_diagnostic_setting.fw[0].id, null)
}
