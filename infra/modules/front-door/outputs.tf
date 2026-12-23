output "id" {
  description = "Front Door profile resource ID"
  value       = azurerm_cdn_frontdoor_profile.main.id
}

output "profile_guid" {
  description = "Front Door profile GUID, sent as the X-Azure-FDID header"
  value       = azurerm_cdn_frontdoor_profile.main.resource_guid
}

output "endpoint_host_name" {
  description = "Public host name of the Front Door endpoint"
  value       = azurerm_cdn_frontdoor_endpoint.main.host_name
}