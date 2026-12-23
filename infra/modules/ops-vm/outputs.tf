output "id" {
  description = "ID of the VM"
  value       = azurerm_linux_virtual_machine.main.id
}

output "name" {
  description = "Name of the VM"
  value       = azurerm_linux_virtual_machine.main.name
}

output "principal_id" {
  description = "Principal ID of the VM's managed identity"
  value       = azurerm_linux_virtual_machine.main.identity[0].principal_id
}

output "private_ip_address" {
  description = "Private IP address of the VM"
  value       = azurerm_network_interface.main.private_ip_address
}
