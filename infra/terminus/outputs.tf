output "vnet_ids" {
  description = "VNet IDs by region"
  value       = { for k, m in module.network : k => m.vnet_id }
}

output "subnet_ids" {
  description = "Subnet IDs by region"
  value       = { for k, m in module.network : k => m.subnet_ids }
}

output "log_analytics_workspace_id" {
  description = "ID of the shared Log Analytics workspace"
  value       = module.log_analytics.id
}

output "key_vault_uris" {
  description = "Key Vault URIs by region"
  value       = { for k, m in module.key_vault : k => m.uri }
}

output "storage_account_names" {
  description = "Storage account names by region"
  value       = { for k, m in module.storage : k => m.storage_account_name }
}

output "acr_login_server" {
  description = "Login server of the shared container registry"
  value       = module.container_registry.url
}

output "postgres_fqdns" {
  description = "PostgreSQL server names by region"
  value       = { for k, m in module.postgres : k => m.server_fqdn }
}

output "redis_hostnames" {
  description = "Redis hostnames by region"
  value       = { for k, m in module.redis : k => m.hostname }
}

output "ai_endpoints" {
  description = "AI Services endpoints by region"
  value       = { for k, m in module.ai_foundry : k => m.endpoint }
}

output "ops_vm_names" {
  description = "Ops VM names by region"
  value       = { for k, m in module.ops_vm : k => m.name }
}

output "resource_group_names" {
  description = "Regional resource group names"
  value       = { for k, m in module.resource_group : k => m.name }
}

output "identity_ids" {
  description = "Managed identity resource IDs by region and service"
  value       = { for key, identity in module.identity : key => identity.id }
}

output "identity_client_ids" {
  description = "Managed identity client IDs by region and service"
  value       = { for key, identity in module.identity : key => identity.client_id }
}

output "identity_principal_ids" {
  description = "Managed identity principal IDs by region and service"
  value       = { for key, identity in module.identity : key => identity.principal_id }
}

output "federated_identity_credential_ids" {
  description = "Federated identity credential IDs by region and service"
  value       = { for key, identity in module.identity : key => identity.federated_identity_credential_id }
}
