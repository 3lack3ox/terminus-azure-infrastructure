resource "azurerm_user_assigned_identity" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_role_assignment" "main" {
  for_each = var.role_assignments

  scope                = each.value.scope
  role_definition_name = each.value.role_definition_name
  principal_id         = azurerm_user_assigned_identity.main.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_federated_identity_credential" "main" {
  name                      = var.federated_credential_name
  user_assigned_identity_id = azurerm_user_assigned_identity.main.id
  audience                  = ["api://AzureADTokenExchange"]
  issuer                    = var.oidc_issuer_url
  subject                   = "system:serviceaccount:${var.kubernetes_namespace}:${var.service_account_name}"

  lifecycle {
    precondition {
      condition     = var.oidc_issuer_url != ""
      error_message = "The AKS cluster has no OIDC issuer. Set oidc_issuer_enabled = true."
    }
  }
}
