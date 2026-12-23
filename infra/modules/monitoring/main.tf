resource "azurerm_monitor_diagnostic_setting" "main" {
  for_each = var.targets

  name                       = each.value.name
  target_resource_id         = each.value.resource_id
  log_analytics_workspace_id = var.log_analytics_workspace_id

  dynamic "enabled_log" {
    for_each = each.value.log_category_group != "" ? [each.value.log_category_group] : []

    content {
      category_group = enabled_log.value
    }
  }

  dynamic "enabled_metric" {
    for_each = each.value.metrics_enabled ? ["AllMetrics"] : []

    content {
      category = enabled_metric.value
    }
  }
}