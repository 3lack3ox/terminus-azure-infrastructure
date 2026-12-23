provider "azurerm" {
  features {}

  # Talk to blob storage with your Entra ID login, not with keys
  storage_use_azuread = true
}