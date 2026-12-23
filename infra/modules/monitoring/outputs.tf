output "diagnostic_setting_ids" {
  description = "IDs of the diagnostic settings, keyed by target"
  value       = { for key, setting in azurerm_monitor_diagnostic_setting.main : key => setting.id }
}