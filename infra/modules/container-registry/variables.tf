variable "name" {
  description = "Name of the Container Registry"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9]{5,50}$", var.name))
    error_message = "Azure Container Registry account must contain 5 to 50 alphanumeric characters without dash (-)."
  }
}

variable "location" {
  description = "Location of the Container Registry"
  type        = string
}

variable "sku_name" {
  description = "The SKU name of the Container Registry"
  type        = string

  validation {
    condition     = var.sku_name == "Premium"
    error_message = "SKU name must be Premium: public access is disabled and private endpoints need it."
  }
}

variable "resource_group_name" {
  description = "Name of the resource group where the Container Registry will be created"
  type        = string
}

variable "georeplication_locations" {
  description = "Azure regions where the registry will be geo-replicated"
  type        = list(string)
}

variable "tags" {
  description = "Tags of the Container Registry"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}
