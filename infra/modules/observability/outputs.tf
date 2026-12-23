output "monitor_workspace_id" {
  description = "Azure Monitor workspace ID (managed Prometheus)"
  value       = azurerm_monitor_workspace.main.id
}

output "data_collection_rule_id" {
  description = "ID of the Prometheus data collection rule"
  value       = azurerm_monitor_data_collection_rule.main.id
}

output "grafana_id" {
  description = "Managed Grafana resource ID"
  value       = azurerm_dashboard_grafana.main.id
}

output "grafana_endpoint" {
  description = "Endpoint of the Grafana instance"
  value       = azurerm_dashboard_grafana.main.endpoint
}