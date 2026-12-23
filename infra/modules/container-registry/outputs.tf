output "name" {
  description = "Name of the Container Registry"
  value       = azurerm_container_registry.main.name
}

output "id" {
  description = "ID of the Container Registry"
  value       = azurerm_container_registry.main.id
}

output "url" {
  description = "URL to log into the Container Registry"
  value       = azurerm_container_registry.main.login_server
}

output "location" {
  description = "Location of the Container Registry"
  value       = azurerm_container_registry.main.location
}
