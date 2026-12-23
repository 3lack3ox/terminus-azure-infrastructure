resource "azurerm_container_registry" "main" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  sku                           = var.sku_name
  admin_enabled                 = false
  public_network_access_enabled = false
  tags                          = var.tags

  dynamic "georeplications" {
    for_each = var.georeplication_locations

    content {
      location                        = georeplications.value
      global_endpoint_routing_enabled = true
      tags                            = var.tags
    }
  }
}

