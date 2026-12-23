#!/usr/bin/env bash
# Verify private DNS and service connectivity from each regional ops VM.
# Run from infra/terminus while the dev workspace is selected.
set -uo pipefail

REGIONS=(eus2 swc)
fail=0

for command in az terraform jq; do
  if ! command -v "$command" >/dev/null 2>&1; then
    echo "FAIL  required command not found: $command"
    exit 1
  fi
done

if [[ "$(terraform workspace show 2>/dev/null)" != "dev" ]]; then
  echo 'FAIL  select the dev Terraform workspace before running this script'
  exit 1
fi

ops_vms="$(terraform output -json ops_vm_names 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output ops_vm_names'
  exit 1
}
resource_groups="$(terraform output -json resource_group_names 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output resource_group_names'
  exit 1
}
subnet_ids="$(terraform output -json subnet_ids 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output subnet_ids'
  exit 1
}
postgres_fqdns="$(terraform output -json postgres_fqdns 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output postgres_fqdns'
  exit 1
}
redis_hostnames="$(terraform output -json redis_hostnames 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output redis_hostnames'
  exit 1
}
key_vault_uris="$(terraform output -json key_vault_uris 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output key_vault_uris'
  exit 1
}
storage_names="$(terraform output -json storage_account_names 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output storage_account_names'
  exit 1
}
ai_endpoints="$(terraform output -json ai_endpoints 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output ai_endpoints'
  exit 1
}
acr_login_server="$(terraform output -raw acr_login_server 2>/dev/null)" || {
  echo 'FAIL  could not read Terraform output acr_login_server'
  exit 1
}

for region in "${REGIONS[@]}"; do
  echo "=== Private connectivity: ${region} ==="

  vm="$(jq -r --arg region "$region" '.[$region] // empty' <<<"$ops_vms")"
  rg="$(jq -r --arg region "$region" '.[$region] // empty' <<<"$resource_groups")"
  subnet_id="$(jq -r --arg region "$region" '.[$region]["snet-private-endpoints"] // empty' <<<"$subnet_ids")"
  postgres_host="$(jq -r --arg region "$region" '.[$region] // empty' <<<"$postgres_fqdns")"
  redis_host="$(jq -r --arg region "$region" '.[$region] // empty' <<<"$redis_hostnames")"
  key_vault_host="$(jq -r --arg region "$region" '.[$region] // empty | sub("^https?://"; "") | sub("/.*$"; "")' <<<"$key_vault_uris")"
  storage_name="$(jq -r --arg region "$region" '.[$region] // empty' <<<"$storage_names")"
  ai_host="$(jq -r --arg region "$region" '.[$region] // empty | sub("^https?://"; "") | sub("/.*$"; "")' <<<"$ai_endpoints")"

  if [[ -z "$vm" || -z "$rg" || -z "$subnet_id" || -z "$postgres_host" || -z "$redis_host" || -z "$key_vault_host" || -z "$storage_name" || -z "$ai_host" || -z "$acr_login_server" ]]; then
    echo "FAIL  one or more required Terraform outputs are missing for $region"
    fail=1
    continue
  fi

  subnet_cidrs="$(az network vnet subnet show --ids "$subnet_id" --query addressPrefixes -o json 2>&1)"
  subnet_status=$?
  if [[ $subnet_status -ne 0 ]]; then
    echo "FAIL  could not read snet-private-endpoints CIDR for $region"
    echo "$subnet_cidrs"
    fail=1
    continue
  fi
  subnet_cidrs="$(jq -r 'if type == "array" then join(",") else . end' <<<"$subnet_cidrs")"

  remote_script="$(cat <<REMOTE
set -u
python3 - "$subnet_cidrs" \\
  postgres "$postgres_host" 5432 \\
  redis "$redis_host" 10000 \\
  key-vault "$key_vault_host" 443 \\
  storage "${storage_name}.blob.core.windows.net" 443 \\
  ai "$ai_host" 443 \\
  container-registry "$acr_login_server" 443 <<'PY'
import ipaddress
import socket
import sys

networks = [ipaddress.ip_network(value) for value in sys.argv[1].split(",") if value]
args = sys.argv[2:]
failed = False

for offset in range(0, len(args), 3):
    service, hostname, port_text = args[offset:offset + 3]
    port = int(port_text)
    try:
        records = socket.getaddrinfo(hostname, None, type=socket.SOCK_STREAM)
        addresses = sorted({record[4][0] for record in records})
    except socket.gaierror as error:
        print(f"FAIL  DNS {service}: {hostname} did not resolve ({error})")
        failed = True
        continue

    inside = []
    for address in addresses:
        ip = ipaddress.ip_address(address)
        if any(ip in network for network in networks):
            inside.append(address)

    if not inside:
        print(f"FAIL  DNS {service}: {hostname} resolved to {', '.join(addresses)}, outside {', '.join(str(network) for network in networks)}")
        failed = True
        continue

    print(f"PASS  DNS {service}: {hostname} -> {', '.join(inside)} (inside {', '.join(str(network) for network in networks)})")

    connected = False
    errors = []
    for address in inside:
        try:
            with socket.create_connection((address, port), timeout=8):
                print(f"PASS  TCP {service}: {address}:{port} connected")
                connected = True
                break
        except OSError as error:
            errors.append(f"{address}: {error}")

    if not connected:
        print(f"FAIL  TCP {service}: port {port} did not connect ({'; '.join(errors)})")
        failed = True

if failed:
    print("RESULT: one or more private connectivity checks FAILED")
    sys.exit(1)

print("RESULT: all private connectivity checks passed")
PY
REMOTE
  )"

  response="$(az vm run-command invoke \
    --resource-group "$rg" \
    --name "$vm" \
    --command-id RunShellScript \
    --scripts "$remote_script" \
    -o json 2>&1)"
  az_status=$?

  if [[ $az_status -ne 0 ]]; then
    echo "FAIL  Run Command failed for $vm in $region"
    echo "$response"
    fail=1
    continue
  fi

  messages="$(jq -r '.value[]?.message // empty' <<<"$response")"
  printf '%s\n' "$messages"
  if [[ "$messages" != *"RESULT: all private connectivity checks passed"* || "$messages" == *"FAIL  "* ]]; then
    echo "FAIL  private connectivity checks did not pass for $region"
    fail=1
  fi
done

echo "----------------------------------------"
if [[ $fail -eq 0 ]]; then
  echo "RESULT: all private connectivity checks passed in both regions"
else
  echo "RESULT: one or more private connectivity checks FAILED"
fi

exit "$fail"
