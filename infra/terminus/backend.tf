terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terminus-tfstate"
    storage_account_name = "stterminustfstatec5c220"
    container_name       = "tfstate"
    key                  = "terminus.tfstate"
    use_azuread_auth     = true # sign in as you, no access keys
  }
}