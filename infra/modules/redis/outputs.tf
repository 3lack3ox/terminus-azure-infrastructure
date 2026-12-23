output "id" {
  description = "ID of the Managed Redis instance"
  value       = azurerm_managed_redis.main.id
}

output "name" {
  description = "Name of the Managed Redis instance"
  value       = azurerm_managed_redis.main.name
}

output "hostname" {
  description = "Hostname used from inside the VNet (name, region and the redis.azure.net suffix)"
  value       = "${azurerm_managed_redis.main.name}.${var.location}.redis.azure.net"
}
