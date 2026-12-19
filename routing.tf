# ==========================================
# The Loop Breaker: Forced Tunneling Routing
# ==========================================

resource "azurerm_route_table" "spoke_udr" {
  name                          = "rt-forced-tunneling-${var.environment}"
  location                      = azurerm_resource_group.rg.location
  resource_group_name           = azurerm_resource_group.rg.name
  bgp_route_propagation_enabled = false
  tags                          = var.tags

  # 1. Forced Tunneling: all internet-bound traffic through the firewall.
  route {
    name                   = "to-firewall"
    address_prefix         = "0.0.0.0/0"
    next_hop_type          = "VirtualAppliance"
    next_hop_in_ip_address = azurerm_firewall.fw.ip_configuration[0].private_ip_address
  }

  # 2. KMS Bypass: Windows activation (TCP 1688) must reach Azure KMS from an
  #    Azure public IP. Microsoft documents two addresses for the Azure Global
  #    cloud: azkms.core.windows.net resolves to 20.118.99.224 and
  #    40.83.235.53, kms.core.windows.net to 20.118.99.224. Other clouds
  #    (US Government, China) use different addresses, see the source.
  #    Re-check these against the source when you upgrade the module:
  #    https://learn.microsoft.com/troubleshoot/azure/virtual-machines/windows/custom-routes-enable-kms-activation
  route {
    name           = "bypass-azure-kms-1"
    address_prefix = "20.118.99.224/32"
    next_hop_type  = "Internet"
  }

  route {
    name           = "bypass-azure-kms-2"
    address_prefix = "40.83.235.53/32"
    next_hop_type  = "Internet"
  }

  # No route for 168.63.129.16 (WireServer, Azure DNS, health probes): it is a
  # virtual IP of the host node and is not subject to user-defined routes, so
  # a route for it has no effect.
  # https://learn.microsoft.com/azure/virtual-network/what-is-ip-address-168-63-129-16

  # 3. Entra ID Bypass: sign-ins from the spoke do not depend on a firewall
  #    rule. Trade-off: this traffic is neither filtered nor logged by the
  #    firewall.
  route {
    name           = "bypass-azure-ad"
    address_prefix = "AzureActiveDirectory"
    next_hop_type  = "Internet"
  }
}

resource "azurerm_subnet_route_table_association" "spoke_binding" {
  for_each       = azurerm_subnet.spoke_workload
  subnet_id      = each.value.id
  route_table_id = azurerm_route_table.spoke_udr.id
}
