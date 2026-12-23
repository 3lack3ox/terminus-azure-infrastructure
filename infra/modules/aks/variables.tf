variable "name" {
  description = "Name of the AKS cluster"
  type        = string

  validation {
    condition     = can(regex("^[a-zA-Z0-9][a-zA-Z0-9-]{0,52}[a-zA-Z0-9]$", var.name))
    error_message = "Name must be 2 to 54 characters: letters, numbers and hyphens."
  }
}

variable "location" {
  description = "Location of the cluster"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group of the cluster"
  type        = string
}

variable "control_plane_identity_name" {
  description = "Name of the user-assigned identity used by the AKS control plane"
  type        = string
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID"
  type        = string
}

variable "subnet_id" {
  description = "ID of snet-aks"
  type        = string
}

variable "kubernetes_version" {
  description = "Kubernetes version, or null for the current default"
  type        = string
  default     = null
}

variable "node_resource_group_name" {
  description = "Name of the node resource group, or null for the Azure default"
  type        = string
  default     = null
}

variable "pod_cidr" {
  description = "Pod CIDR for the overlay network"
  type        = string
  default     = "192.168.0.0/16"
}

variable "service_cidr" {
  description = "Service CIDR, which must not overlap any VNet"
  type        = string
  default     = "172.16.0.0/16"
}

variable "dns_service_ip" {
  description = "DNS service IP inside the service CIDR"
  type        = string
  default     = "172.16.0.10"
}

variable "system_pool" {
  description = "System pool settings (it cannot scale to zero)"
  type = object({
    vm_size    = string
    node_count = number
  })
  default = {
    vm_size    = "Standard_D2s_v7"
    node_count = 1
  }

  validation {
    condition     = var.system_pool.node_count >= 1
    error_message = "The system pool needs at least one node."
  }
}

variable "workload_pool" {
  description = "Workload pool settings"
  type = object({
    vm_size   = string
    min_count = number
    max_count = number
  })
  default = {
    vm_size   = "Standard_D2s_v7"
    min_count = 1
    max_count = 2
  }

  validation {
    condition     = var.workload_pool.min_count <= var.workload_pool.max_count
    error_message = "workload_pool min_count must not exceed max_count."
  }
}

variable "ai_pool" {
  description = "AI pool settings (autoscales from zero)"
  type = object({
    vm_size   = string
    min_count = number
    max_count = number
  })
  default = {
    vm_size   = "Standard_D2s_v7"
    min_count = 0
    max_count = 1
  }

  validation {
    condition     = var.ai_pool.min_count == 0 && var.ai_pool.max_count >= 1
    error_message = "The ai pool must autoscale from 0 with a maximum of at least 1."
  }
}

variable "acr_id" {
  description = "ID of the global container registry (kubelet gets AcrPull)"
  type        = string
}

variable "log_analytics_workspace_id" {
  description = "ID of the global Log Analytics workspace (Container Insights)"
  type        = string
}

variable "application_gateway" {
  description = "App Gateway for the AGIC add-on, or null"
  type = object({
    id                = string
    subnet_id         = string
    resource_group_id = string
  })
  default = null
}

variable "cluster_role_assignments" {
  description = "AKS RBAC roles on the cluster, keyed by purpose"
  type = map(object({
    principal_id         = string
    role_definition_name = string
    principal_type       = string
  }))
  default = {}
}

variable "tags" {
  description = "Tags of the cluster and pools"
  type        = map(string)

  validation {
    condition     = alltrue([for key in ["project", "env", "owner", "managed-by"] : contains(keys(var.tags), key)])
    error_message = "Tags must include project, env, owner and managed-by."
  }
}