locals {
  subnets = {
    "snet-appgw"             = cidrsubnet(var.address_space, 8, 0)
    "snet-private-endpoints" = cidrsubnet(var.address_space, 8, 1)
    "AzureBastionSubnet"     = cidrsubnet(var.address_space, 10, 8)
    "snet-ops"               = cidrsubnet(var.address_space, 11, 24)
    "snet-aks"               = cidrsubnet(var.address_space, 6, 1)
  }
}

resource "azurerm_virtual_network" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  address_space       = [var.address_space]
  tags                = var.tags
}

resource "azurerm_subnet" "main" {
  for_each             = local.subnets
  name                 = each.key
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.main.name
  address_prefixes     = [each.value]
}

resource "azurerm_network_security_group" "main" {
  for_each            = var.nsg_names
  name                = each.value
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_subnet_network_security_group_association" "main" {
  for_each                  = var.nsg_names
  subnet_id                 = azurerm_subnet.main[each.key].id
  network_security_group_id = azurerm_network_security_group.main[each.key].id

  lifecycle {
    precondition {
      condition     = contains(keys(local.subnets), each.key)
      error_message = "This subnet is not one of the derived subnets."
    }
  }
}

resource "azurerm_network_security_rule" "front_door_https" {
  name                        = var.app_gateway_nsg_rule_names.front_door_https
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.main["snet-appgw"].name
  priority                    = 100
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "443"
  source_address_prefix       = "AzureFrontDoor.Backend"
  destination_address_prefix  = "*"
}

resource "azurerm_network_security_rule" "gateway_manager" {
  name                        = var.app_gateway_nsg_rule_names.gateway_manager
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.main["snet-appgw"].name
  priority                    = 110
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "Tcp"
  source_port_range           = "*"
  destination_port_range      = "65200-65535"
  source_address_prefix       = "GatewayManager"
  destination_address_prefix  = "*"
}

resource "azurerm_network_security_rule" "azure_lb" {
  name                        = var.app_gateway_nsg_rule_names.azure_lb
  resource_group_name         = var.resource_group_name
  network_security_group_name = azurerm_network_security_group.main["snet-appgw"].name
  priority                    = 120
  direction                   = "Inbound"
  access                      = "Allow"
  protocol                    = "*"
  source_port_range           = "*"
  destination_port_range      = "*"
  source_address_prefix       = "AzureLoadBalancer"
  destination_address_prefix  = "*"
}

resource "azurerm_public_ip" "main" {
  name                = var.pip_name
  resource_group_name = var.resource_group_name
  location            = var.location
  allocation_method   = var.allocation_method
  sku                 = var.pip_sku
  tags                = var.tags
}

resource "azurerm_nat_gateway" "main" {
  name                = var.nat_gateway_name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku_name            = var.nat_gateway_sku
  tags                = var.tags
}

resource "azurerm_nat_gateway_public_ip_association" "main" {
  nat_gateway_id       = azurerm_nat_gateway.main.id
  public_ip_address_id = azurerm_public_ip.main.id
}

resource "azurerm_subnet_nat_gateway_association" "main" {
  for_each       = var.nat_gateway_subnet_names
  subnet_id      = azurerm_subnet.main[each.key].id
  nat_gateway_id = azurerm_nat_gateway.main.id

  # The gateway needs its public IP before a subnet can use it
  depends_on = [azurerm_nat_gateway_public_ip_association.main]

  lifecycle {
    precondition {
      condition     = contains(keys(local.subnets), each.key)
      error_message = "This subnet is not one of the derived subnets."
    }
  }
}
