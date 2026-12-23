# Premium and private-only, as in the architecture diagram: no public IP
resource "azurerm_bastion_host" "main" {
  name                = var.name
  resource_group_name = var.resource_group_name
  location            = var.location
  sku                 = "Premium"
  tags                = var.tags

  ip_configuration {
    name      = var.ip_configuration_name
    subnet_id = var.subnet_id
  }
}