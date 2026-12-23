output "id" {
  description = "Application Gateway resource ID"
  value       = azurerm_application_gateway.main.id
}

output "name" {
  description = "Application Gateway name"
  value       = azurerm_application_gateway.main.name
}

output "public_ip_id" {
  description = "Application Gateway frontend public IP resource ID"
  value       = azurerm_public_ip.main.id
}

output "public_ip_address" {
  description = "Application Gateway frontend public IP address"
  value       = azurerm_public_ip.main.ip_address
}

output "firewall_policy_id" {
  description = "WAF policy resource ID associated with the gateway"
  value       = azurerm_web_application_firewall_policy.main.id
}

output "subnet_id" {
  description = "Subnet ID used by the Application Gateway"
  value       = var.subnet_id
}

output "resource_group_id" {
  description = "Resource group ID used by the Application Gateway"
  value       = var.resource_group_id
}

output "public_ip_fqdn" {
  description = "Azure DNS name of the gateway public IP"
  value       = azurerm_public_ip.main.fqdn
}
