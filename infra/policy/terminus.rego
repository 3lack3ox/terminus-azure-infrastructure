package main

import rego.v1

required_tags := {"project", "env", "owner", "managed-by"}

appgw_allowed_sources := {"AzureFrontDoor.Backend", "GatewayManager", "AzureLoadBalancer"}

# Every managed resource the plan leaves in place (deleted ones have no "after")
resources := [rc |
	some rc in input.resource_changes
	rc.mode == "managed"
	rc.change.after != null
]

# Rule 1: no public network access, whatever the attribute is called
deny contains msg if {
	some rc in resources
	some key, value in rc.change.after
	startswith(key, "public_network_access")
	public_access_enabled(value)
	msg := sprintf("Rule 1 (public network access): %s has %s = %v", [rc.address, key, value])
}

public_access_enabled(value) if value == true

public_access_enabled(value) if {
	is_string(value)
	lower(value) == "enabled"
}

# Rule 2: AKS clusters must be private, with local accounts off
deny contains msg if {
	some rc in resources
	rc.type == "azurerm_kubernetes_cluster"
	object.get(rc.change.after, "private_cluster_enabled", false) != true
	msg := sprintf("Rule 2 (private AKS): %s is not a private cluster", [rc.address])
}

deny contains msg if {
	some rc in resources
	rc.type == "azurerm_kubernetes_cluster"
	object.get(rc.change.after, "local_account_disabled", false) != true
	msg := sprintf("Rule 2 (private AKS): %s has local accounts enabled", [rc.address])
}

# Rule 3: every resource that supports tags carries the four required tags
deny contains msg if {
	some rc in resources
	"tags" in object.keys(rc.change.after)
	some tag in required_tags
	not has_tag(rc.change.after.tags, tag)
	msg := sprintf("Rule 3 (required tags): %s is missing the tag %s", [rc.address, tag])
}

has_tag(tags, tag) if {
	is_object(tags)
	object.get(tags, tag, "") != ""
}

# Rule 4: the ACR admin user stays off
deny contains msg if {
	some rc in resources
	rc.type == "azurerm_container_registry"
	object.get(rc.change.after, "admin_enabled", false) == true
	msg := sprintf("Rule 4 (ACR admin user): %s has the admin user enabled", [rc.address])
}

# Rule 5a: the App Gateway subnet accepts only Front Door, GatewayManager and the load balancer
deny contains msg if {
	some r in inbound_allow_rules
	is_appgw_nsg(r.nsg)
	some source in r.sources
	not source in appgw_allowed_sources
	msg := sprintf("Rule 5 (NSG inbound): %s, rule %s allows inbound from %s on the App Gateway subnet", [r.address, r.name, source])
}

# Rule 5b: nothing else accepts inbound traffic from the internet
deny contains msg if {
	some r in inbound_allow_rules
	not is_appgw_nsg(r.nsg)
	some source in r.sources
	is_open_source(source)
	msg := sprintf("Rule 5 (NSG inbound): %s, rule %s allows inbound from %s", [r.address, r.name, source])
}

# One entry per inbound allow rule, from standalone rules and from inline security_rule blocks
inbound_allow_rules contains r if {
	some rc in resources
	rc.type == "azurerm_network_security_rule"
	a := rc.change.after
	is_inbound_allow(a)
	r := {
		"address": rc.address,
		"nsg": object.get(a, "network_security_group_name", ""),
		"name": object.get(a, "name", ""),
		"sources": sources(a),
	}
}

inbound_allow_rules contains r if {
	some rc in resources
	rc.type == "azurerm_network_security_group"
	some rule in as_list(object.get(rc.change.after, "security_rule", []))
	is_inbound_allow(rule)
	r := {
		"address": rc.address,
		"nsg": object.get(rc.change.after, "name", ""),
		"name": object.get(rule, "name", ""),
		"sources": sources(rule),
	}
}

is_inbound_allow(rule) if {
	lower(object.get(rule, "direction", "")) == "inbound"
	lower(object.get(rule, "access", "")) == "allow"
}

# The App Gateway NSG is found by its name, which comes from local.nsg_names
is_appgw_nsg(name) if contains(lower(name), "snet-appgw")

is_open_source(source) if lower(source) in {"*", "internet", "any", "0.0.0.0/0"}

sources(rule) := array.concat(single_source(rule), many_sources(rule))

single_source(rule) := [s |
	s := object.get(rule, "source_address_prefix", "")
	is_string(s)
	s != ""
]

many_sources(rule) := [s |
	some s in as_list(object.get(rule, "source_address_prefixes", []))
	is_string(s)
]

as_list(x) := x if is_array(x)

as_list(x) := [] if not is_array(x)