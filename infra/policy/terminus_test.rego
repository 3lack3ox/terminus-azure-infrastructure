package main

import rego.v1

good_tags := {"project": "terminus", "env": "dev", "owner": "jason", "managed-by": "terraform"}

mk_plan(rs) := {"resource_changes": rs}

mk(address, type, after) := {
	"address": address,
	"type": type,
	"mode": "managed",
	"change": {"actions": ["create"], "after": after},
}

test_rule1_denies_storage_public_access_enabled if {
	r := mk("azurerm_storage_account.main", "azurerm_storage_account", {"public_network_access": "Enabled", "tags": good_tags})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule1_denies_boolean_public_access if {
	r := mk("azurerm_dashboard_grafana.main", "azurerm_dashboard_grafana", {"public_network_access_enabled": true, "tags": good_tags})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule1_allows_disabled if {
	a := mk("azurerm_storage_account.main", "azurerm_storage_account", {"public_network_access": "Disabled", "tags": good_tags})
	b := mk("azurerm_container_registry.main", "azurerm_container_registry", {"public_network_access_enabled": false, "tags": good_tags})
	count(deny) == 0 with input as mk_plan([a, b])
}

test_rule2_denies_public_cluster if {
	r := mk("azurerm_kubernetes_cluster.main", "azurerm_kubernetes_cluster", {"private_cluster_enabled": false, "local_account_disabled": true, "tags": good_tags})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule2_denies_local_accounts if {
	r := mk("azurerm_kubernetes_cluster.main", "azurerm_kubernetes_cluster", {"private_cluster_enabled": true, "local_account_disabled": false, "tags": good_tags})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule2_allows_private_cluster if {
	r := mk("azurerm_kubernetes_cluster.main", "azurerm_kubernetes_cluster", {"private_cluster_enabled": true, "local_account_disabled": true, "tags": good_tags})
	count(deny) == 0 with input as mk_plan([r])
}

test_rule3_denies_missing_tag if {
	r := mk("azurerm_resource_group.main", "azurerm_resource_group", {"tags": {"project": "terminus", "env": "dev", "managed-by": "terraform"}})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule3_denies_null_tags if {
	r := mk("azurerm_resource_group.main", "azurerm_resource_group", {"tags": null})
	count(deny) == 4 with input as mk_plan([r])
}

test_rule3_ignores_resources_without_tags if {
	r := mk("azurerm_role_assignment.main", "azurerm_role_assignment", {"scope": "x"})
	count(deny) == 0 with input as mk_plan([r])
}

test_rule4_denies_admin_user if {
	r := mk("azurerm_container_registry.main", "azurerm_container_registry", {"admin_enabled": true, "tags": good_tags})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule4_allows_admin_user_off if {
	r := mk("azurerm_container_registry.main", "azurerm_container_registry", {"admin_enabled": false, "tags": good_tags})
	count(deny) == 0 with input as mk_plan([r])
}

test_rule5_denies_open_source_on_appgw_nsg if {
	r := mk("azurerm_network_security_rule.web", "azurerm_network_security_rule", {"name": "allow-web", "network_security_group_name": "nsg-snet-appgw-terminus-dev-eus2", "direction": "Inbound", "access": "Allow", "source_address_prefix": "*"})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule5_denies_internet_on_other_nsg if {
	r := mk("azurerm_network_security_rule.web", "azurerm_network_security_rule", {"name": "allow-web", "network_security_group_name": "nsg-snet-aks-terminus-dev-eus2", "direction": "Inbound", "access": "Allow", "source_address_prefix": "Internet"})
	count(deny) == 1 with input as mk_plan([r])
}

test_rule5_allows_the_three_trusted_sources if {
	a := mk("azurerm_network_security_rule.a", "azurerm_network_security_rule", {"name": "a", "network_security_group_name": "nsg-snet-appgw-x", "direction": "Inbound", "access": "Allow", "source_address_prefix": "AzureFrontDoor.Backend"})
	b := mk("azurerm_network_security_rule.b", "azurerm_network_security_rule", {"name": "b", "network_security_group_name": "nsg-snet-appgw-x", "direction": "Inbound", "access": "Allow", "source_address_prefix": "GatewayManager"})
	c := mk("azurerm_network_security_rule.c", "azurerm_network_security_rule", {"name": "c", "network_security_group_name": "nsg-snet-appgw-x", "direction": "Inbound", "access": "Allow", "source_address_prefix": "AzureLoadBalancer"})
	count(deny) == 0 with input as mk_plan([a, b, c])
}

test_rule5_allows_vnet_traffic_on_other_nsg if {
	r := mk("azurerm_network_security_rule.web", "azurerm_network_security_rule", {"name": "allow-web", "network_security_group_name": "nsg-snet-aks-terminus-dev-eus2", "direction": "Inbound", "access": "Allow", "source_address_prefix": "VirtualNetwork"})
	count(deny) == 0 with input as mk_plan([r])
}

test_rule5_ignores_deny_rules if {
	r := mk("azurerm_network_security_rule.web", "azurerm_network_security_rule", {"name": "block-all", "network_security_group_name": "nsg-snet-aks-terminus-dev-eus2", "direction": "Inbound", "access": "Deny", "source_address_prefix": "*"})
	count(deny) == 0 with input as mk_plan([r])
}