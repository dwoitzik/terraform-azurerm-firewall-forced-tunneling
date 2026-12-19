# ==========================================
# Firewall Logging (opt-in)
# ==========================================

# Azure collects resource logs only once a diagnostic setting routes them
# somewhere. Without var.log_analytics_workspace_id the firewall filters
# traffic but leaves no record of what it allowed or dropped.
resource "azurerm_monitor_diagnostic_setting" "fw" {
  count = var.log_analytics_workspace_id == null ? 0 : 1

  name                           = "diag-afw-${var.environment}"
  target_resource_id             = azurerm_firewall.fw.id
  log_analytics_workspace_id     = var.log_analytics_workspace_id
  log_analytics_destination_type = "Dedicated"

  enabled_log {
    category_group = "allLogs"
  }

  metric {
    category = "AllMetrics"
  }
}
