plugin "azurerm" {
  enabled = true
  version = "0.33.0"   # check the latest release of tflint-ruleset-azurerm
  source  = "github.com/terraform-linters/tflint-ruleset-azurerm"
}

# Terraform version is pinned in the root module.
# Child modules only declare required providers.
rule "terraform_required_version" {
  enabled = false
}

# Dev resources must support the assignment's destroy-and-rebuild cycle.
# Bootstrap state resources have prevent_destroy enabled.
rule "azurerm_resources_missing_prevent_destroy" {
  enabled = false
}