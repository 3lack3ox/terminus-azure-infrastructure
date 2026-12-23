variable "name" {
  description = "Name of the user-assigned managed identity"
  type        = string
}

variable "location" {
  description = "Azure region for the identity"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group containing the identity"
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

variable "role_assignments" {
  description = "Azure RBAC assignments for this identity, keyed by a stable purpose"
  type = map(object({
    scope                = string
    role_definition_name = string
  }))
  default = {}
}

variable "oidc_issuer_url" {
  description = "AKS OIDC issuer URL; null until the cluster exists"
  type        = string
}

variable "kubernetes_namespace" {
  description = "Namespace containing the federated Kubernetes service account"
  type        = string
  default     = "terminus"
}

variable "service_account_name" {
  description = "Kubernetes service account name federated to this identity"
  type        = string
}

variable "federated_credential_name" {
  description = "Name of the federated identity credential"
  type        = string
}
