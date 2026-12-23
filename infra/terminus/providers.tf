provider "azurerm" {
  features {
    key_vault {
      purge_soft_delete_on_destroy    = true # destroy frees the name, so a rebuild can reuse it
      recover_soft_deleted_key_vaults = true # safety net if a soft-deleted vault with this name exists
    }

    resource_group {
      prevent_deletion_if_contains_resources = true # refuse to delete a group holding things Terraform doesn't manage
    }

    log_analytics_workspace {
      permanently_delete_on_destroy = true # workspace name is free again after destroy
    }
  }
}