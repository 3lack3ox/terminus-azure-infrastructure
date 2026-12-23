#!/usr/bin/env bash
# Plans the selected workspace and runs the policy gates against the plan.
# Usage: infra/policy/check-plan.sh            (plan the current workspace, then check it)
#        infra/policy/check-plan.sh plan.json  (check a plan that is already in JSON)
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
policy_dir="$root/infra/policy"
work_dir="$root/infra/terminus"

if [ "${1:-}" != "" ]; then
  plan_json="$1"
else
  tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  cd "$work_dir"
  env_name="$(terraform workspace show)"
  terraform plan -input=false -lock=false -var-file="tfvars/${env_name}.tfvars" -out="$tmp/plan.tfplan" > /dev/null
  terraform show -json "$tmp/plan.tfplan" > "$tmp/plan.json"
  plan_json="$tmp/plan.json"
fi

conftest test --policy "$policy_dir" "$plan_json"