output "private_endpoint_ids" {
  description = "IDs of the created Private Endpoints"
  value       = { for key, endpoint in azurerm_private_endpoint.main : key => endpoint.id }
}