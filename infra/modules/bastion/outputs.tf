output "id" {
  description = "Bastion host resource ID"
  value       = azurerm_bastion_host.main.id
}

output "name" {
  description = "Bastion host name"
  value       = azurerm_bastion_host.main.name
}

output "dns_name" {
  description = "FQDN of the bastion host"
  value       = azurerm_bastion_host.main.dns_name
}

output "private_only_enabled" {
  description = "Whether the bastion host is deployed in private-only mode"
  value       = azurerm_bastion_host.main.private_only_enabled
}