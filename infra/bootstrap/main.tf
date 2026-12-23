data "azurerm_client_config" "current" {}

locals {
  project = "terminus"

  # Same inputs always give the same suffix, so names never change
  suffix = substr(md5("${data.azurerm_client_config.current.subscription_id}-${local.project}-tfstate"), 0, 6)

  tags = {
    project    = local.project
    env        = "shared"
    owner      = var.owner
    managed-by = "terraform"
  }
}

resource "azurerm_resource_group" "main" {
  name     = "rg-${local.project}-tfstate"
  location = var.location
  tags     = local.tags
}

resource "azurerm_storage_account" "main" {
  name                     = "st${local.project}tfstate${local.suffix}"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = "LRS"

  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  shared_access_key_enabled       = false # no access keys
  default_to_oauth_authentication = true

  blob_properties {
    versioning_enabled = true # keeps old copies of the state file
    delete_retention_policy {
      days = 7
    }
    container_delete_retention_policy {
      days = 7
    }
  }

  tags = local.tags

  lifecycle {
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.main.id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true
  }
}

# Lets you (the signed-in user) read and write the state blobs
resource "azurerm_role_assignment" "state_access" {
  scope                = azurerm_storage_account.main.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.current.object_id
}