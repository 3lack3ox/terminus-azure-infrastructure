#!/usr/bin/env bash
# Smoke test for the dev environment across both regions and the global layer.
set -uo pipefail

REGIONS=(eus2 swc)
REGION_PREFIXES=(10.10 10.20)
GLOBAL_RG="rg-terminus-dev-global"
fail=0

# check <description> <expected> <actual>
check() {
  if [[ "$2" == "$3" ]]; then
    echo "PASS  $1"
  else
    echo "FAIL  $1 (expected: $2, got: $3)"
    fail=1
  fi
}

# check_tags <resource group>
check_tags() {
  local rg="$1"
  local resources
  local missing_tags

  if ! resources="$(az resource list -g "$rg" -o json)"; then
    echo "FAIL  Could not list resources in $rg for tag validation"
    fail=1
    return
  fi

  if ! jq -e 'type == "array"' >/dev/null <<<"$resources"; then
    echo "FAIL  Resource list for $rg was not valid JSON array data"
    fail=1
    return
  fi

  if [[ "$(jq 'length' <<<"$resources")" -eq 0 ]]; then
    echo "FAIL  No resources found for tag validation in $rg"
    fail=1
    return
  fi

  missing_tags="$(jq -r '
    .[]
    | select(
        .tags == null or
        .tags.project == null or
        .tags.env == null or
        .tags.owner == null or
        .tags["managed-by"] == null
      )
    | .id
  ' <<<"$resources")"

  check "All resources in $rg have required tags" "" \
    "$missing_tags"
}

# check_resource_group_tags <resource group>
check_resource_group_tags() {
  local rg="$1"
  check "Resource group has required tags [$rg]" "true" \
    "$(az group show --name "$rg" --query 'tags.project != null && tags.env != null && tags.owner != null && tags."managed-by" != null' -o tsv)"
}

for i in "${!REGIONS[@]}"; do
  region="${REGIONS[$i]}"
  prefix="${REGION_PREFIXES[$i]}"
  rg="rg-terminus-dev-${region}"
  vnet="vnet-terminus-dev-${region}"

  echo "=== Region: ${region} ==="
  if [[ "$(az group exists --name "$rg")" != "true" ]]; then
    echo "FAIL  resource group $rg does not exist"
    fail=1
    continue
  fi
  check_resource_group_tags "$rg"

  kv="$(az keyvault list -g "$rg" --query '[0].name' -o tsv)"
  storage="$(az storage account list -g "$rg" --query '[0].name' -o tsv)"

  # VNet and the five cidrsubnet-derived subnets
  check "VNet address space [$region]" "${prefix}.0.0/16" \
    "$(az network vnet show -g "$rg" -n "$vnet" --query 'addressSpace.addressPrefixes[0]' -o tsv)"
  check "snet-appgw CIDR [$region]" "${prefix}.0.0/24" \
    "$(az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n snet-appgw --query 'addressPrefixes[0]' -o tsv)"
  check "snet-private-endpoints CIDR [$region]" "${prefix}.1.0/24" \
    "$(az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n snet-private-endpoints --query 'addressPrefixes[0]' -o tsv)"
  check "AzureBastionSubnet CIDR [$region]" "${prefix}.2.0/26" \
    "$(az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n AzureBastionSubnet --query 'addressPrefixes[0]' -o tsv)"
  check "snet-ops CIDR [$region]" "${prefix}.3.0/27" \
    "$(az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n snet-ops --query 'addressPrefixes[0]' -o tsv)"
  check "snet-aks CIDR [$region]" "${prefix}.4.0/22" \
    "$(az network vnet subnet show -g "$rg" --vnet-name "$vnet" -n snet-aks --query 'addressPrefixes[0]' -o tsv)"
  check "Subnet count [$region]" "5" \
    "$(az network vnet subnet list -g "$rg" --vnet-name "$vnet" --query 'length(@)' -o tsv)"

  # NAT Gateway is attached only to snet-aks and snet-ops
  check "NAT Gateway subnets [$region]" $'snet-aks\nsnet-ops' \
    "$(az network vnet subnet list -g "$rg" --vnet-name "$vnet" --query '[?natGateway!=null].name' -o tsv | sort)"

  # Regional PaaS resources must have public network access disabled
  if [[ -n "$kv" ]]; then
    check "Key Vault public network access [$region]" "Disabled" \
      "$(az keyvault show -n "$kv" -g "$rg" --query properties.publicNetworkAccess -o tsv)"
    check "Key Vault uses RBAC [$region]" "true" \
      "$(az keyvault show -n "$kv" -g "$rg" --query properties.enableRbacAuthorization -o tsv)"
  else
    echo "FAIL  Key Vault not found in $rg"
    fail=1
  fi

  if [[ -n "$storage" ]]; then
    check "Storage public network access [$region]" "Disabled" \
      "$(az storage account show -g "$rg" -n "$storage" --query publicNetworkAccess -o tsv)"
  else
    echo "FAIL  Storage account not found in $rg"
    fail=1
  fi

  check_tags "$rg"
done

echo "=== Global layer ==="
if [[ "$(az group exists --name "$GLOBAL_RG")" != "true" ]]; then
  echo "FAIL  resource group $GLOBAL_RG does not exist"
  fail=1
else
  acr="$(az acr list -g "$GLOBAL_RG" --query '[0].name' -o tsv)"
  if [[ -n "$acr" ]]; then
    check "ACR public network access" "Disabled" \
      "$(az acr show -n "$acr" -g "$GLOBAL_RG" --query publicNetworkAccess -o tsv)"
    check "ACR admin user disabled" "false" \
      "$(az acr show -n "$acr" -g "$GLOBAL_RG" --query adminUserEnabled -o tsv)"
  else
    echo "FAIL  ACR not found in $GLOBAL_RG"
    fail=1
  fi

  workspace="$(az monitor log-analytics workspace list -g "$GLOBAL_RG" --query '[0].name' -o tsv)"
  if [[ -n "$workspace" ]]; then
    check "Log Analytics retention [$GLOBAL_RG]" "30" \
      "$(az monitor log-analytics workspace show -g "$GLOBAL_RG" -n "$workspace" --query retentionInDays -o tsv)"
  else
    echo "FAIL  Log Analytics workspace not found in $GLOBAL_RG"
    fail=1
  fi

  check_resource_group_tags "$GLOBAL_RG"
  check_tags "$GLOBAL_RG"
fi

echo "----------------------------------------"
if [[ $fail -eq 0 ]]; then
  echo "RESULT: all checks passed"
else
  echo "RESULT: one or more checks FAILED"
fi

exit "$fail"
