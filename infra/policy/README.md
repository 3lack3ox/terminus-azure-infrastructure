# Policy gates

Rego rules for Conftest. They run against `terraform show -json` of a plan,
as a pre-commit hook now and in CI from Week 10.

| Rule | What it blocks | Why |
|------|----------------|-----|
| 1 Public network access | Any attribute starting with `public_network_access` set to `true` or `Enabled`, including provider defaults | PaaS must be reached only through private endpoints |
| 2 Private AKS | A cluster without `private_cluster_enabled`, or without `local_account_disabled` | The API server must not be on the internet, and logins must go through Entra |
| 3 Required tags | A taggable resource missing `project`, `env`, `owner` or `managed-by`, or with an empty value | Cost and ownership tracking |
| 4 ACR admin user | `admin_enabled = true` on a registry | The admin user is a shared password |
| 5 NSG inbound | On the App Gateway NSG, an inbound allow from any source other than AzureFrontDoor.Backend, GatewayManager or AzureLoadBalancer. On every other NSG, an inbound allow from `*`, `Internet`, `Any` or `0.0.0.0/0` | Front Door is the only way in |

## Limits
- Rule 1 reads top-level attributes only, not nested blocks.
- Rule 3 skips resources with no `tags` attribute (role assignments, diagnostic settings).
- Rule 5 finds the App Gateway NSG by `snet-appgw` in its name.
- Rules also check resources that are not changing, so an old unsafe resource still fails.

## Running
- Unit tests: `conftest verify --policy infra/policy`
- Real plan: `infra/policy/check-plan.sh`