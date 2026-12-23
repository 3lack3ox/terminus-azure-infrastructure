variable "name" {
  description = "Bastion host name, supplied by the root module"
  type        = string
}

variable "ip_configuration_name" {
  description = "IP configuration name, supplied by the root module"
  type        = string
}

variable "location" {
  description = "Azure region of the bastion host"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the bastion host and its public IP"
  type        = string
}

variable "subnet_id" {
  description = "ID of AzureBastionSubnet (it must be named that and be at least a /26)"
  type        = string
}

variable "tags" {
  description = "Required project tags"
  type        = map(string)

  validation {
    condition = alltrue([
      for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)
    ])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}