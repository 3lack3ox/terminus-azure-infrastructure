variable "name" {
  description = "Name of the VM"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,62}[a-zA-Z0-9]$", var.name))
    error_message = "VM name must be 2 to 64 characters: letters, numbers and hyphens, starting with a letter."
  }
}

variable "nic_name" {
  description = "Name of the network interface"
  type        = string
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "location" {
  description = "Location of the VM"
  type        = string
}

variable "subnet_id" {
  description = "ID of the snet-ops subnet"
  type        = string
}

variable "vm_size" {
  description = "VM size"
  type        = string
  default     = "Standard_D2s_v7"
}

variable "admin_username" {
  description = "Administrator user name"
  type        = string
  default     = "terminusadmin"
}

variable "admin_ssh_public_key" {
  description = "SSH public key (the public half only) for the administrator"
  type        = string

  validation {
    condition     = startswith(var.admin_ssh_public_key, "ssh-")
    error_message = "admin_ssh_public_key must be an SSH public key starting with ssh-."
  }
}

variable "tags" {
  description = "Tags of the VM and its network interface"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}

variable "acr_id" {
  description = "ID of the global container registry (the VM identity gets AcrPush)"
  type        = string
}

variable "key_vault_id" {
  description = "ID of the region's Key Vault (the VM identity may write secrets for the identity proof)"
  type        = string
}