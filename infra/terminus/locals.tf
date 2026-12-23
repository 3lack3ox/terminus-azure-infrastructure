locals {
  project = "terminus"

  # Short codes keep the global names under Azure's 24 character limit
  env_codes = {
    dev     = "dev"
    staging = "stg"
    prod    = "prd"
  }

  env_short = local.env_codes[var.environment]

  regional = {
    for key, r in var.regions : key => {
      location      = r.location
      address_space = r.address_space
      base          = "${local.project}-${local.env_short}-${key}"
    }
  }

  global_suffix = substr(md5("${data.azurerm_client_config.current.subscription_id}-${local.project}-${local.env_short}-global"), 0, 6)

  global = {
    resource_group             = "rg-${local.project}-${local.env_short}-global"
    log_analytics              = "log-${local.project}-${local.env_short}-global"
    registry                   = "acr${local.project}${local.env_short}${local.global_suffix}"
    front_door_profile         = "afd-${local.project}-${local.env_short}-global"
    front_door_endpoint        = "fde-${local.project}-${local.env_short}"
    front_door_origin_group    = "og-${local.project}-${local.env_short}-global"
    front_door_route           = "route-${local.project}-${local.env_short}-global"
    front_door_waf_policy      = "wafafd${local.project}${local.env_short}"
    front_door_security_policy = "secpol-${local.project}-${local.env_short}-global"
    prometheus_workspace       = "amw-${local.project}-${local.env_short}-global"
    prometheus_rule            = "dcr-prom-${local.project}-${local.env_short}-global"
    grafana                    = "amg-${local.project}-${local.env_short}-${local.global_suffix}"
  }

  # The same inputs always give the same 6 characters, so a rebuild keeps its names
  suffix = {
    for key, r in local.regional : key =>
    substr(md5("${data.azurerm_client_config.current.subscription_id}-${r.base}"), 0, 6)
  }

  names = {
    for key, r in local.regional : key => {
      resource_group = "rg-${r.base}"
      vnet           = "vnet-${r.base}"
      nat_gateway    = "ng-${r.base}"
      public_ip      = "pip-ng-${r.base}"
      key_vault      = "kv-${local.project}-${local.env_short}-${local.suffix[key]}"
      storage        = "st${local.project}${local.env_short}${local.suffix[key]}"
      postgres       = "pg-${local.project}-${local.env_short}-${key}-${local.suffix[key]}"
      redis          = "redis-${local.project}-${local.env_short}-${key}-${local.suffix[key]}"
      ai             = "ai-${local.project}-${local.env_short}-${key}-${local.suffix[key]}"
      ops_vm         = "vm-${r.base}"
      ops_nic        = "nic-${r.base}"
      pe_key_vault   = "pe-kv-${r.base}"
      pe_storage     = "pe-st-${r.base}"
      pe_postgres    = "pe-pg-${r.base}"
      pe_registry    = "pe-acr-${r.base}"
      pe_ai          = "pe-ai-${r.base}"
      pe_redis       = "pe-redis-${r.base}"
      identities = {
        for service in var.services : service => {
          managed_identity     = "id-${r.base}-${service}"
          federated_credential = "fic-${r.base}-${service}"
        }
      }
      app_gateway = {
        gateway                   = "agw-${r.base}"
        public_ip                 = "pip-agw-${r.base}"
        firewall_policy           = "waf-agw-${r.base}"
        front_door_rule           = "requirefdid${key}"
        gateway_ip_configuration  = "gwip-${key}"
        frontend_ip_configuration = "feip-${key}"
        frontend_port             = "https-${key}"
        backend_address_pool      = "be-${key}"
        backend_http_settings     = "behttp-${key}"
        http_listener             = "https-${key}"
        request_routing_rule      = "route-${key}"
        ssl_certificate           = "tls-${key}"
        identity                  = "id-agw-${r.base}"
        certificate_secret        = "tls-agw-${key}"
        dns_label                 = "agw-${local.project}-${local.env_short}-${local.suffix[key]}"
        nsg_rules = {
          front_door_https = "allow-frontdoor-https-${key}"
          gateway_manager  = "allow-gateway-manager-${key}"
          azure_lb         = "allow-azure-lb-${key}"
        }
      }
      aks                        = "aks-${r.base}"
      aks_control_plane_identity = "id-aks-${r.base}"
      front_door_origin          = "origin-${r.base}"
      diagnostics = {
        app_gateway            = "diag-agw-${r.base}"
        key_vault              = "diag-kv-${r.base}"
        postgres               = "diag-pg-${r.base}"
        redis                  = "diag-redis-${r.base}"
        prometheus_association = "dcra-prom-${r.base}"
      }
      bastion                  = "bas-${r.base}"
      bastion_ip_configuration = "ipconfig-${key}"
    }
  }

  nsg_subnets = ["snet-appgw", "snet-private-endpoints", "snet-ops", "snet-aks"]

  nsg_names = {
    for key, r in local.regional : key => {
      for s in local.nsg_subnets : s => "nsg-${s}-${r.base}"
    }
  }

  # The only subnets that get the NAT Gateway
  nat_gateway_subnets = toset(["snet-aks", "snet-ops"])

  tags = {
    project    = local.project
    env        = var.environment
    owner      = var.owner
    managed-by = "terraform"
  }

  private_dns_zones = toset([
    "privatelink.postgres.database.azure.com",
    "privatelink.redis.azure.net",
    "privatelink.vaultcore.azure.net",
    "privatelink.blob.core.windows.net",
    "privatelink.azurecr.io",
    "privatelink.openai.azure.com",
    "privatelink.cognitiveservices.azure.com",
    "privatelink.services.ai.azure.com"
  ])

  pe_names = {
    for key, n in local.names : key => {
      key_vault = n.pe_key_vault
      storage   = n.pe_storage
      postgres  = n.pe_postgres
      redis     = n.pe_redis
      ai        = n.pe_ai
      registry  = n.pe_registry
    }
  }

  identities = merge([
    for region_key in keys(local.regional) : {
      for service in var.services : "${region_key}-${service}" => {
        region  = region_key
        service = service
      }
    }
  ]...)

  identity_roles = {
    for identity_key, identity_details in local.identities :
    identity_key => merge(
      contains(["document-ai", "support-assistant"], identity_details.service) ? {
        openai = {
          scope                = module.ai_foundry[identity_details.region].id
          role_definition_name = "Cognitive Services OpenAI User"
        }
      } : {},

      identity_details.service == "document-ai" ? {
        documents = {
          scope                = module.storage[identity_details.region].storage_container_id
          role_definition_name = "Storage Blob Data Contributor"
        }

        key_vault_secrets = {
          scope                = module.key_vault[identity_details.region].id
          role_definition_name = "Key Vault Secrets User"
        }
      } : {}
    )
  }
}
