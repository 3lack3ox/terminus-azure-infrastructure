output "id" {
  description = "ID of the AI Services account"
  value       = azurerm_cognitive_account.main.id
}

output "name" {
  description = "Name of the AI Services account"
  value       = azurerm_cognitive_account.main.name
}

output "endpoint" {
  description = "Endpoint of the account"
  value       = azurerm_cognitive_account.main.endpoint
}

output "deployment_names" {
  description = "Names of the model deployments"
  value       = keys(azurerm_cognitive_deployment.main)
}
