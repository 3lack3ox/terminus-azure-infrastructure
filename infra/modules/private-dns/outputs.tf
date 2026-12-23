output "private_dns_zone_ids" {
  description = "IDs of the created Private DNS Zones"
  value       = { for key, zone in azurerm_private_dns_zone.main : key => zone.id }
}

output "virtual_network_link_ids" {
  description = "IDs of the created Private DNS Zone VNet links"
  value       = { for key, link in azurerm_private_dns_zone_virtual_network_link.main : key => link.id }
}