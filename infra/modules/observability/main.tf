resource "azurerm_monitor_workspace" "main" {
  name                          = var.workspace_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags
}

# One rule for both clusters: Prometheus metrics go to the Azure Monitor workspace
resource "azurerm_monitor_data_collection_rule" "main" {
  name                        = var.data_collection_rule_name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  kind                        = "Linux"
  data_collection_endpoint_id = azurerm_monitor_workspace.main.default_data_collection_endpoint_id
  tags                        = var.tags

  destinations {
    monitor_account {
      monitor_account_id = azurerm_monitor_workspace.main.id
      name               = "prometheus-destination"
    }
  }

  data_sources {
    prometheus_forwarder {
      name    = "prometheus-source"
      streams = ["Microsoft-PrometheusMetrics"]
    }
  }

  data_flow {
    streams      = ["Microsoft-PrometheusMetrics"]
    destinations = ["prometheus-destination"]
  }
}

resource "azurerm_monitor_data_collection_rule_association" "rule" {
  for_each = var.clusters

  name                    = each.value.rule_association_name
  target_resource_id      = each.value.cluster_id
  data_collection_rule_id = azurerm_monitor_data_collection_rule.main.id
}

# The name is filled in automatically when an endpoint is given
resource "azurerm_monitor_data_collection_rule_association" "endpoint" {
  for_each = { for key, cluster in var.clusters : key => cluster if cluster.location == var.location }

  target_resource_id          = each.value.cluster_id
  data_collection_endpoint_id = azurerm_monitor_workspace.main.default_data_collection_endpoint_id
}

resource "azurerm_dashboard_grafana" "main" {
  name                          = var.grafana_name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  grafana_major_version         = var.grafana_major_version
  public_network_access_enabled = var.public_network_access_enabled
  tags                          = var.tags

  identity {
    type = "SystemAssigned"
  }

  azure_monitor_workspace_integrations {
    resource_id = azurerm_monitor_workspace.main.id
  }
}

resource "azurerm_role_assignment" "grafana_prometheus" {
  scope                = azurerm_monitor_workspace.main.id
  role_definition_name = "Monitoring Data Reader"
  principal_id         = azurerm_dashboard_grafana.main.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_role_assignment" "grafana_logs" {
  scope                = var.log_analytics_workspace_id
  role_definition_name = "Log Analytics Reader"
  principal_id         = azurerm_dashboard_grafana.main.identity[0].principal_id
  principal_type       = "ServicePrincipal"
}