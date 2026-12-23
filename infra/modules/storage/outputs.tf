output "storage_account_name" {
  description = "The name of the Storage Account"
  value       = azurerm_storage_account.main.name
}

output "storage_account_id" {
  description = "ID of the Storage Account"
  value       = azurerm_storage_account.main.id
}

output "storage_container_name" {
  description = "The name of the Storage Container"
  value       = azurerm_storage_container.main.name
}

output "storage_container_id" {
  description = "ID of the Storage Container"
  value       = azurerm_storage_container.main.id
}

