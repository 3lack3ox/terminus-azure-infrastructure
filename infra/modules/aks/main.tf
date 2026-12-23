# Identity the control plane uses to manage networking in snet-aks
resource "azurerm_user_assigned_identity" "cluster" {
  name                = var.control_plane_identity_name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

resource "azurerm_role_assignment" "cluster_network" {
  scope                = var.subnet_id
  role_definition_name = "Network Contributor"
  principal_id         = azurerm_user_assigned_identity.cluster.principal_id
  principal_type       = "ServicePrincipal"
}

resource "azurerm_kubernetes_cluster" "main" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  dns_prefix          = var.name
  kubernetes_version  = var.kubernetes_version
  node_resource_group = var.node_resource_group_name
  sku_tier            = "Free"

  # Private, Entra only, no local accounts
  private_cluster_enabled             = true
  private_dns_zone_id                 = "System"
  private_cluster_public_fqdn_enabled = false
  local_account_disabled              = true
  oidc_issuer_enabled                 = true
  workload_identity_enabled           = true

  node_provisioning_profile {
    mode = "Manual"
  }

  azure_active_directory_role_based_access_control {
    azure_rbac_enabled = true
    tenant_id          = var.tenant_id
  }

  identity {
    type         = "UserAssigned"
    identity_ids = [azurerm_user_assigned_identity.cluster.id]
  }

  # System pool: CoreDNS and add-ons only
  default_node_pool {
    name = "system"
    # Azure accepts Standard_D2s_v7; tflint ruleset 0.33.0 does not know this size
    # tflint-ignore: azurerm_kubernetes_cluster_default_node_pool_invalid_vm_size
    vm_size                      = var.system_pool.vm_size
    node_count                   = var.system_pool.node_count
    vnet_subnet_id               = var.subnet_id
    only_critical_addons_enabled = true
    temporary_name_for_rotation  = "systemtmp"

    upgrade_settings {
      max_surge = "10%"
    }
  }

  network_profile {
    network_plugin      = "azure"
    network_plugin_mode = "overlay"
    network_policy      = "cilium"
    network_data_plane  = "cilium"
    outbound_type       = "userAssignedNATGateway"
    pod_cidr            = var.pod_cidr
    service_cidr        = var.service_cidr
    dns_service_ip      = var.dns_service_ip
  }

  key_vault_secrets_provider {
    secret_rotation_enabled = true
  }

  oms_agent {
    log_analytics_workspace_id      = var.log_analytics_workspace_id
    msi_auth_for_monitoring_enabled = true
  }

  monitor_metrics {}

  dynamic "ingress_application_gateway" {
    for_each = var.application_gateway == null ? [] : [var.application_gateway]
    content {
      gateway_id = ingress_application_gateway.value.id
    }
  }

  tags = var.tags

  # The role must exist before the cluster is created
  depends_on = [azurerm_role_assignment.cluster_network]
}

resource "azurerm_kubernetes_cluster_node_pool" "workload" {
  name                  = "workload"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  mode                  = "User"
  # Azure accepts Standard_D2s_v7; tflint ruleset 0.33.0 does not know this size
  # tflint-ignore: azurerm_kubernetes_cluster_node_pool_invalid_vm_size
  vm_size              = var.workload_pool.vm_size
  vnet_subnet_id       = var.subnet_id
  auto_scaling_enabled = true
  min_count            = var.workload_pool.min_count
  max_count            = var.workload_pool.max_count
  node_labels          = { workload = "general" }
  tags                 = var.tags
  upgrade_settings {
    max_surge = "10%"
  }

  lifecycle {
    ignore_changes = [node_count] # the autoscaler changes this
  }
}

resource "azurerm_kubernetes_cluster_node_pool" "ai" {
  name                  = "ai"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.main.id
  mode                  = "User"
  # Azure accepts Standard_D2s_v7; tflint ruleset 0.33.0 does not know this size
  # tflint-ignore: azurerm_kubernetes_cluster_node_pool_invalid_vm_size
  vm_size              = var.ai_pool.vm_size
  vnet_subnet_id       = var.subnet_id
  auto_scaling_enabled = true
  min_count            = var.ai_pool.min_count
  max_count            = var.ai_pool.max_count
  node_labels          = { workload = "ai" }
  node_taints          = ["workload=ai:NoSchedule"]
  tags                 = var.tags
  upgrade_settings {
    max_surge = "10%"
  }

  lifecycle {
    ignore_changes = [node_count]
  }
}

# Kubelet pulls images from the global registry
resource "azurerm_role_assignment" "acr_pull" {
  scope                = var.acr_id
  role_definition_name = "AcrPull"
  principal_id         = azurerm_kubernetes_cluster.main.kubelet_identity[0].object_id
  principal_type       = "ServicePrincipal"
}

# Who may use the cluster: you (command invoke) and the ops VM (deploys)
resource "azurerm_role_assignment" "cluster" {
  for_each             = var.cluster_role_assignments
  scope                = azurerm_kubernetes_cluster.main.id
  role_definition_name = each.value.role_definition_name
  principal_id         = each.value.principal_id
  principal_type       = each.value.principal_type
}

# The add-on creates its own identity in the node resource group, so find it by attribute
locals {
  agic_object_id = var.application_gateway == null ? null : azurerm_kubernetes_cluster.main.ingress_application_gateway[0].ingress_application_gateway_identity[0].object_id
}

resource "azurerm_role_assignment" "agic" {
  for_each = var.application_gateway == null ? {} : {
    gateway = { scope = var.application_gateway.id, role = "Contributor" }
    group   = { scope = var.application_gateway.resource_group_id, role = "Reader" }
    subnet  = { scope = var.application_gateway.subnet_id, role = "Network Contributor" }
  }

  scope                = each.value.scope
  role_definition_name = each.value.role
  principal_id         = local.agic_object_id
  principal_type       = "ServicePrincipal"
}