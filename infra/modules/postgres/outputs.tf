output "server_id" {
  description = "ID of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.main.id
}

output "server_name" {
  description = "Name of the PostgreSQL Flexible Server"
  value       = azurerm_postgresql_flexible_server.main.name
}

output "server_fqdn" {
  description = "Fully qualified domain name of the server"
  value       = azurerm_postgresql_flexible_server.main.fqdn
}

output "entra_administrator_id" {
  description = "ID of the Entra administrator assignment"
  value       = azurerm_postgresql_flexible_server_active_directory_administrator.main.id
}

output "database_ids" {
  description = "IDs of the created databases"
  value       = { for key, database in azurerm_postgresql_flexible_server_database.main : key => database.id }
}
