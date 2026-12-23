moved {
  from = module.resource_group
  to   = module.resource_group["eus2"]
}
moved {
  from = module.network
  to   = module.network["eus2"]
}
moved {
  from = module.key_vault
  to   = module.key_vault["eus2"]
}
moved {
  from = module.storage
  to   = module.storage["eus2"]
}

data "azurerm_client_config" "current" {}

# Fails the plan when the environment variable and the workspace disagree
resource "terraform_data" "workspace_guard" {
  lifecycle {
    precondition {
      condition     = var.environment == terraform.workspace
      error_message = "Workspace \"${terraform.workspace}\" cannot apply environment \"${var.environment}\". Select the matching workspace and tfvars file."
    }
  }
}

module "resource_group" {
  for_each = local.regional
  source   = "../modules/resource-group"
  name     = local.names[each.key].resource_group
  location = each.value.location
  tags     = local.tags

  # Nothing is created until the guard has passed
  depends_on = [terraform_data.workspace_guard]
}

module "resource_group_global" {
  source     = "../modules/resource-group"
  name       = local.global.resource_group
  location   = local.regional[var.global_region].location
  tags       = local.tags
  depends_on = [terraform_data.workspace_guard]
}

module "network" {
  for_each                   = local.regional
  source                     = "../modules/network"
  name                       = local.names[each.key].vnet
  location                   = each.value.location
  resource_group_name        = module.resource_group[each.key].name
  address_space              = var.regions[each.key].address_space
  nsg_names                  = local.nsg_names[each.key]
  app_gateway_nsg_rule_names = local.names[each.key].app_gateway.nsg_rules
  nat_gateway_name           = local.names[each.key].nat_gateway
  pip_name                   = local.names[each.key].public_ip
  nat_gateway_subnet_names   = local.nat_gateway_subnets
  tags                       = local.tags
}

module "log_analytics" {
  source              = "../modules/log-analytics"
  name                = local.global.log_analytics
  location            = local.regional[var.global_region].location
  resource_group_name = module.resource_group_global.name
  sku_name            = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = local.tags
}

module "key_vault" {
  for_each            = local.regional
  source              = "../modules/key-vault"
  name                = local.names[each.key].key_vault
  location            = each.value.location
  resource_group_name = module.resource_group[each.key].name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  sku_name            = "standard"
  tags                = local.tags
}

module "storage" {
  for_each                 = local.regional
  source                   = "../modules/storage"
  name                     = local.names[each.key].storage
  location                 = each.value.location
  resource_group_name      = module.resource_group[each.key].name
  account_tier             = "Standard"
  account_replication_type = "LRS"
  public_network_access    = "Disabled"
  storage_container_name   = "documents"
  tags                     = local.tags
}

module "container_registry" {
  source                   = "../modules/container-registry"
  name                     = local.global.registry
  location                 = local.regional[var.global_region].location
  resource_group_name      = module.resource_group_global.name
  sku_name                 = "Premium"
  georeplication_locations = [for k, r in local.regional : r.location if k != var.global_region]
  tags                     = local.tags
}

module "postgres" {
  for_each            = local.regional
  source              = "../modules/postgres"
  name                = local.names[each.key].postgres
  location            = each.value.location
  resource_group_name = module.resource_group[each.key].name
  tenant_id           = data.azurerm_client_config.current.tenant_id
  object_id           = data.azurerm_client_config.current.object_id
  principal_name      = var.principal_name
  principal_type      = "User"
  databases           = var.databases
  sku_name            = var.regions[each.key].postgres_sku
  tags                = local.tags
}

module "redis" {
  for_each                  = local.regional
  source                    = "../modules/redis"
  name                      = local.names[each.key].redis
  location                  = each.value.location
  resource_group_name       = module.resource_group[each.key].name
  high_availability_enabled = var.high_availability_enabled
  tags                      = local.tags
}

module "ai_foundry" {
  for_each            = local.regional
  source              = "../modules/ai-foundry"
  name                = local.names[each.key].ai
  location            = each.value.location
  resource_group_name = module.resource_group[each.key].name
  tags                = local.tags
}

module "ops_vm" {
  for_each             = local.regional
  source               = "../modules/ops-vm"
  name                 = local.names[each.key].ops_vm
  nic_name             = local.names[each.key].ops_nic
  location             = each.value.location
  resource_group_name  = module.resource_group[each.key].name
  subnet_id            = module.network[each.key].subnet_ids["snet-ops"]
  admin_ssh_public_key = var.admin_ssh_public_key
  acr_id               = module.container_registry.id
  key_vault_id         = module.key_vault[each.key].id
  tags                 = local.tags
}

module "private_dns" {
  for_each                   = local.regional
  source                     = "../modules/private-dns"
  private_dns_zones          = local.private_dns_zones
  resource_group_name        = module.resource_group[each.key].name
  virtual_network_id         = module.network[each.key].vnet_id
  virtual_network_link_names = { for z in local.private_dns_zones : z => "link-${replace(z, ".", "-")}-${each.value.base}" }
  tags                       = local.tags
  tags_virtual_network_link  = local.tags
}

locals {
  dns_zone_ids = { for key, m in module.private_dns : key => m.private_dns_zone_ids }
}

module "private_endpoints" {
  for_each            = local.regional
  source              = "../modules/private-endpoint"
  location            = each.value.location
  resource_group_name = module.resource_group[each.key].name
  subnet_id           = module.network[each.key].subnet_ids["snet-private-endpoints"]
  tags                = local.tags

  private_endpoint_names = local.pe_names[each.key]
  connection_names       = { for k, n in local.pe_names[each.key] : k => "${n}-conn" }
  dns_zone_group_names   = { for k, n in local.pe_names[each.key] : k => "${n}-dns" }

  private_connection_resource_ids = {
    key_vault = module.key_vault[each.key].id
    storage   = module.storage[each.key].storage_account_id
    postgres  = module.postgres[each.key].server_id
    redis     = module.redis[each.key].id
    ai        = module.ai_foundry[each.key].id
    registry  = module.container_registry.id
  }

  subresource_names = {
    key_vault = ["vault"]
    storage   = ["blob"]
    postgres  = ["postgresqlServer"]
    redis     = ["redisEnterprise"]
    ai        = ["account"]
    registry  = ["registry"]
  }

  private_dns_zone_ids = {
    key_vault = [local.dns_zone_ids[each.key]["privatelink.vaultcore.azure.net"]]
    storage   = [local.dns_zone_ids[each.key]["privatelink.blob.core.windows.net"]]
    postgres  = [local.dns_zone_ids[each.key]["privatelink.postgres.database.azure.com"]]
    redis     = [local.dns_zone_ids[each.key]["privatelink.redis.azure.net"]]
    registry  = [local.dns_zone_ids[each.key]["privatelink.azurecr.io"]]
    ai = [
      local.dns_zone_ids[each.key]["privatelink.openai.azure.com"],
      local.dns_zone_ids[each.key]["privatelink.cognitiveservices.azure.com"],
      local.dns_zone_ids[each.key]["privatelink.services.ai.azure.com"],
    ]
  }
}

module "identity" {
  for_each = local.identities
  source   = "../modules/identity"

  name                      = local.names[each.value.region].identities[each.value.service].managed_identity
  location                  = local.regional[each.value.region].location
  resource_group_name       = module.resource_group[each.value.region].name
  tags                      = local.tags
  role_assignments          = local.identity_roles[each.key]
  service_account_name      = each.value.service
  federated_credential_name = local.names[each.value.region].identities[each.value.service].federated_credential
  oidc_issuer_url           = module.aks[each.value.region].oidc_issuer_url
}

locals {
  aks_role_assignments = { for key, r in local.regional : key => {
    me_user = {
      principal_id         = data.azurerm_client_config.current.object_id
      role_definition_name = "Azure Kubernetes Service Cluster User Role"
      principal_type       = "User"
    }
    me_admin = {
      principal_id         = data.azurerm_client_config.current.object_id
      role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
      principal_type       = "User"
    }
    opsvm_user = {
      principal_id         = module.ops_vm[key].principal_id
      role_definition_name = "Azure Kubernetes Service Cluster User Role"
      principal_type       = "ServicePrincipal"
    }
    opsvm_admin = {
      principal_id         = module.ops_vm[key].principal_id
      role_definition_name = "Azure Kubernetes Service RBAC Cluster Admin"
      principal_type       = "ServicePrincipal"
    }
  } }
}

module "aks" {
  for_each = local.regional
  source   = "../modules/aks"

  name                        = local.names[each.key].aks
  control_plane_identity_name = local.names[each.key].aks_control_plane_identity
  location                    = each.value.location
  resource_group_name         = module.resource_group[each.key].name
  tenant_id                   = data.azurerm_client_config.current.tenant_id
  subnet_id                   = module.network[each.key].subnet_ids["snet-aks"]
  acr_id                      = module.container_registry.id
  log_analytics_workspace_id  = module.log_analytics.id
  application_gateway         = null
  cluster_role_assignments    = local.aks_role_assignments[each.key]
  tags                        = local.tags

  depends_on = [module.network]
}

module "app_gateway" {
  for_each = local.regional
  source   = "../modules/app-gateway"

  name                           = local.names[each.key].app_gateway.gateway
  public_ip_name                 = local.names[each.key].app_gateway.public_ip
  firewall_policy_name           = local.names[each.key].app_gateway.firewall_policy
  front_door_rule_name           = local.names[each.key].app_gateway.front_door_rule
  identity_name                  = local.names[each.key].app_gateway.identity
  public_ip_domain_name_label    = local.names[each.key].app_gateway.dns_label
  gateway_ip_configuration_name  = local.names[each.key].app_gateway.gateway_ip_configuration
  frontend_ip_configuration_name = local.names[each.key].app_gateway.frontend_ip_configuration
  frontend_port_name             = local.names[each.key].app_gateway.frontend_port
  backend_address_pool_name      = local.names[each.key].app_gateway.backend_address_pool
  backend_http_settings_name     = local.names[each.key].app_gateway.backend_http_settings
  http_listener_name             = local.names[each.key].app_gateway.http_listener
  request_routing_rule_name      = local.names[each.key].app_gateway.request_routing_rule
  ssl_certificate_name           = local.names[each.key].app_gateway.ssl_certificate

  location            = each.value.location
  resource_group_name = module.resource_group[each.key].name
  resource_group_id   = module.resource_group[each.key].id
  subnet_id           = module.network[each.key].subnet_ids["snet-appgw"]

  front_door_profile_guid = module.front_door.profile_guid

  key_vault_id                        = module.key_vault[each.key].id
  ssl_certificate_key_vault_secret_id = "${trimsuffix(module.key_vault[each.key].uri, "/")}/secrets/${local.names[each.key].app_gateway.certificate_secret}"

  tags = local.tags

  # The NSG rules and association must exist before the gateway
  depends_on = [module.network]
}

module "front_door" {
  source = "../modules/front-door"

  profile_name         = local.global.front_door_profile
  endpoint_name        = local.global.front_door_endpoint
  origin_group_name    = local.global.front_door_origin_group
  route_name           = local.global.front_door_route
  firewall_policy_name = local.global.front_door_waf_policy
  security_policy_name = local.global.front_door_security_policy
  resource_group_name  = module.resource_group_global.name

  # With a domain set, Front Door connects to <region>.<domain_name>, which the gateway certificate covers
  origins = {
    for key, gateway in module.app_gateway : key => {
      name      = local.names[key].front_door_origin
      host_name = var.domain_name != null ? "${key}.${var.domain_name}" : gateway.public_ip_address
    }
  }

  origin_certificate_name_check_enabled = var.domain_name != null

  tags = local.tags
}

module "monitoring" {
  for_each = local.regional
  source   = "../modules/monitoring"

  log_analytics_workspace_id = module.log_analytics.id

  targets = {
    app_gateway = {
      name        = local.names[each.key].diagnostics.app_gateway
      resource_id = module.app_gateway[each.key].id
    }
    key_vault = {
      name        = local.names[each.key].diagnostics.key_vault
      resource_id = module.key_vault[each.key].id
    }
    postgres = {
      name        = local.names[each.key].diagnostics.postgres
      resource_id = module.postgres[each.key].server_id
    }
    redis = {
      name               = local.names[each.key].diagnostics.redis
      resource_id        = module.redis[each.key].id
      log_category_group = ""
    }
  }
}

module "observability" {
  source = "../modules/observability"

  workspace_name             = local.global.prometheus_workspace
  data_collection_rule_name  = local.global.prometheus_rule
  grafana_name               = local.global.grafana
  location                   = local.regional[var.global_region].location
  resource_group_name        = module.resource_group_global.name
  log_analytics_workspace_id = module.log_analytics.id

  clusters = {
    for key, cluster in module.aks : key => {
      cluster_id            = cluster.id
      location              = local.regional[key].location
      rule_association_name = local.names[key].diagnostics.prometheus_association
    }
  }

  tags = local.tags
}

module "bastion" {
  for_each = { for key, r in local.regional : key => r if var.enable_bastion }
  source   = "../modules/bastion"

  name                  = local.names[each.key].bastion
  ip_configuration_name = local.names[each.key].bastion_ip_configuration
  location              = each.value.location
  resource_group_name   = module.resource_group[each.key].name
  subnet_id             = module.network[each.key].subnet_ids["AzureBastionSubnet"]
  tags                  = local.tags
}