resource "azurerm_private_endpoint" "main" {
  for_each            = var.private_endpoint_names
  name                = each.value
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = var.connection_names[each.key]
    private_connection_resource_id = var.private_connection_resource_ids[each.key]
    subresource_names              = var.subresource_names[each.key]
    is_manual_connection           = false
  }

  private_dns_zone_group {
    name                 = var.dns_zone_group_names[each.key]
    private_dns_zone_ids = var.private_dns_zone_ids[each.key]
  }

  tags = var.tags
}
