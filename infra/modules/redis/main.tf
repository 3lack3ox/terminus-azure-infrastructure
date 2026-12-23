resource "azurerm_managed_redis" "main" {
  name                      = var.name
  resource_group_name       = var.resource_group_name
  location                  = var.location
  sku_name                  = var.sku_name
  public_network_access     = var.public_network_access
  high_availability_enabled = var.high_availability_enabled

  default_database {
    client_protocol                    = "Encrypted"
    access_keys_authentication_enabled = false
  }

  tags = var.tags
}
