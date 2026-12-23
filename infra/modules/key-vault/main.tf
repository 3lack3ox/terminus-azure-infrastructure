resource "azurerm_key_vault" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tenant_id           = var.tenant_id
  sku_name            = var.sku_name

  purge_protection_enabled      = false
  rbac_authorization_enabled    = true
  public_network_access_enabled = false

  soft_delete_retention_days = var.soft_delete_retention_days
  tags                       = var.tags

}
