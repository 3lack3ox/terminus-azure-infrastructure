output "id" {
  description = "Resource ID of the user-assigned managed identity"
  value       = azurerm_user_assigned_identity.main.id
}

output "name" {
  description = "Name of the user-assigned managed identity"
  value       = azurerm_user_assigned_identity.main.name
}

output "client_id" {
  description = "Client ID used by workload identity federation"
  value       = azurerm_user_assigned_identity.main.client_id
}

output "principal_id" {
  description = "Principal ID used for Azure role assignments"
  value       = azurerm_user_assigned_identity.main.principal_id
}

output "role_assignment_ids" {
  description = "Role assignment resource IDs keyed by assignment purpose"
  value       = { for key, assignment in azurerm_role_assignment.main : key => assignment.id }
}

output "federated_identity_credential_id" {
  description = "Federated credential ID, null until an OIDC issuer is supplied"
  value       = azurerm_federated_identity_credential.main.id
}
