resource "azurerm_private_dns_zone" "main" {
  for_each            = var.private_dns_zones
  name                = each.value
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "main" {
  for_each            = var.virtual_network_link_names
  name                = each.value
  private_dns_zone_id = azurerm_private_dns_zone.main[each.key].id
  virtual_network_id  = var.virtual_network_id
  tags                = var.tags_virtual_network_link
}