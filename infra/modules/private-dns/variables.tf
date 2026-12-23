variable "private_dns_zones" {
  description = "Names of the private DNS zones to create"
  type        = set(string)
}

variable "resource_group_name" {
  description = "Name of the resource group where the zones are created"
  type        = string
}

variable "virtual_network_link_names" {
  description = "Names of the VNet links, keyed by DNS zone name"
  type        = map(string)

  validation {
    condition     = alltrue([for k in keys(var.virtual_network_link_names) : contains(var.private_dns_zones, k)])
    error_message = "Every key in virtual_network_link_names must be one of private_dns_zones."
  }
}

variable "virtual_network_id" {
  description = "ID of the virtual network the zones are linked to"
  type        = string
}

variable "tags" {
  description = "Tags of the zones and links"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}

variable "tags_virtual_network_link" {
  description = "Tags of the Private DNS Zone"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags_virtual_network_link), key
      )
    ])
    error_message = "Tags must include project, env, owner, and managed-by."
  }
}