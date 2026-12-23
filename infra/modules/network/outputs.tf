output "vnet_id" {
  description = "The ID of the Virtual Network"
  value       = azurerm_virtual_network.main.id
}

output "vnet_name" {
  description = "The name of the Virtual Network"
  value       = azurerm_virtual_network.main.name
}

output "subnet_ids" {
  description = "A map of subnet keys/names to their corresponding subnet IDs"
  value       = { for k, subnet in azurerm_subnet.main : k => subnet.id }
}

output "nsg_ids" {
  description = "A map of NSG keys/names to their corresponding Network Security Group IDs"
  value       = { for k, nsg in azurerm_network_security_group.main : k => nsg.id }
}

output "nat_gateway_id" {
  description = "The ID of the NAT Gateway"
  value       = azurerm_nat_gateway.main.id
}

output "public_ip_id" {
  description = "The ID of the NAT Gateway Public IP"
  value       = azurerm_public_ip.main.id
}