
# Terminus Infrastructure

Terraform configuration for the Terminus platform on Microsoft Azure. The project provisions a multi-region infrastructure foundation with reusable modules, private networking, managed services, Kubernetes, identity integration, monitoring and policy-as-code controls.

The development environment is deployed across **East US 2** and **Sweden Central**. Staging and production configurations are defined but have not been applied.

## Layout

```text
infra/
  bootstrap/       Remote state storage (run once)
  modules/         Reusable Terraform modules
    resource-group/
    network/
    log-analytics/
    key-vault/
    storage/
    container-registry/
    private-dns/
    private-endpoint/
    postgres/
    redis/
    ai-foundry/
    ops-vm/
    identity/
    aks/
    app-gateway/
    front-door/
    monitoring/
    observability/
    bastion/
  terminus/        Root module
    tfvars/
      dev.tfvars
      staging.tfvars
      prod.tfvars
  scripts/
    smoke.sh
    smoke-private.sh
  policy/          Policy gates (Rego rules for Conftest)
  tests/           Test manifests and scripts
  .pre-commit-config.yaml
```

The regional modules are called using `for_each` over a `regions` map. The map keys identify the deployment regions and are used to associate resources within each region.

The module structure remains flat: the root module calls the reusable modules, and modules do not call other modules.

Each region has its own network, data services, private endpoints, private AKS cluster, Application Gateway, workload identities, monitoring resources and operations VM.

The global layer contains resources shared across both regions:

- Azure Container Registry.
- Log Analytics workspace.
- Azure Front Door, serving as the public entry point.
- Azure Monitor workspace with managed Prometheus and Grafana.

## Prerequisites

The following tools and access are required:

- Terraform, using the version specified in `terminus/versions.tf`.
- AzureRM provider pinned to `~> 5.13.0`.
- Azure CLI.
- `jq`, `pre-commit`, `tflint`, `terraform-docs` and Checkov.
- Conftest for policy validation.
- Appropriate Azure subscription permissions. The bootstrap configuration creates a role assignment and requires Owner-level access.
- A configurable domain and DNS access, plus Certbot, for the development Application Gateway certificate.

The required Azure resource providers must be registered before deployment. These include providers for networking, compute, storage, identity, monitoring, Kubernetes, databases, AI services and Azure Front Door.

Set the Azure authentication environment variables in the deployment shell:

```bash
export ARM_TENANT_ID=<tenant-id>
export ARM_SUBSCRIPTION_ID=<subscription-id>
```

Real tenant and subscription identifiers should not be committed to Git.

The operations VM also requires an SSH public key. This is supplied through the environment's Terraform variables using `admin_ssh_public_key`.

Only the public key belongs in the Terraform configuration. The corresponding private key must remain outside the repository.

## Bootstrap

The bootstrap configuration creates the resources required for Terraform remote state:

- A resource group.
- A storage account.
- A `tfstate` container.

The storage account has shared access keys disabled. Authentication uses Microsoft Entra ID, and the bootstrap configuration assigns the Storage Blob Data Contributor role.

Bootstrap uses local state because the remote backend does not exist yet. Its state file must not be committed to Git.

After bootstrap completes, the storage account name is added to `terminus/backend.tf` so the main configuration can use the remote backend.

The bootstrap resources are shared infrastructure and should not be destroyed as part of normal environment lifecycle operations.

## Deploy and manage dev

The development environment is deployed across East US 2 and Sweden Central using the same regional modules. Region-specific configuration is supplied through the `regions` map in the development tfvars file.

From `infra/terminus`, the normal deployment workflow is:

```bash
terraform init
terraform workspace select -or-create dev
terraform apply -var-file=tfvars/dev.tfvars
```

After deployment, the smoke-test scripts validate the provisioned resources and private connectivity:

```bash
../scripts/smoke.sh
../scripts/smoke-private.sh
```

The checks cover resource configuration and connectivity from the operations VMs.

Each Terraform workspace has a separate state blob. A guard in `main.tf` checks that `var.environment` matches the selected workspace, helping prevent accidental deployment with the wrong environment configuration.

After a successful deployment, a subsequent plan should report **No changes**.

Development resources should be destroyed when they are no longer needed. The NAT Gateway, Premium Container Registry, PostgreSQL, Redis and operations VMs can incur ongoing costs.

Staging and production use the same module structure and have their own tfvars files. They are configured for planning and validation but have not been applied.

## Build dev in two stages

A fresh development deployment requires two stages because the Application Gateway depends on a certificate stored in Key Vault, while the Key Vault is private and is accessed through the operations VM.

The operations VM and private connectivity must therefore be available before the gateway can complete its configuration.

**Stage A: clusters, identities and private endpoints**

The first stage provisions the infrastructure required to access the private Key Vault and prepare the cluster and identity dependencies.

Terraform targeted applies were used to establish these dependencies before the remaining infrastructure was deployed.

**Certificate import**

The trusted TLS certificate is imported into the regional Key Vaults through the operations VMs.

The certificate files are kept outside the repository. They must not be committed to Git or exposed in deployment logs.

**Stage B: remaining infrastructure**

After the certificate is available in Key Vault, the remaining Terraform configuration can be applied.

A final plan is used to confirm that the deployed configuration matches the Terraform state and that no unexpected changes remain.

## Domain and certificate

The Application Gateways serve HTTPS traffic and require certificates issued by a trusted certificate authority.

For the development environment:

- Each regional gateway has a DNS name.
- DNS records point to the Azure DNS names associated with the gateways.
- A wildcard certificate is used for the development subdomains.
- The certificate is issued through Let's Encrypt using a DNS challenge.
- Certificate files and PFX material are stored outside the repository.
- The `domain_name` variable controls whether the certificate-related configuration is enabled.

Staging and production currently leave the domain configuration empty. Their certificate and domain configuration has not been deployed or validated.

Certificate renewal is an operational responsibility and is not currently automated.

## Naming convention

Resource naming is defined centrally in `terminus/locals.tf`. Modules receive resource names from the root configuration rather than generating their own names.

The naming convention uses the project name, environment, region and resource type where applicable.

| Resource | Pattern |
|---|---|
| Regional resource group | `rg-terminus-<env>-<region>` |
| Global resource group | `rg-terminus-<env>-global` |
| Virtual network | `vnet-terminus-<env>-<region>` |
| Network security group | `nsg-<subnet>-terminus-<env>-<region>` |
| NAT Gateway | `ng-terminus-<env>-<region>` |
| Log Analytics workspace | `log-terminus-<env>-global` |
| Key Vault | `kv-terminus-<env>-<suffix>` |
| Storage account | `stterminus<env><suffix>` |
| Container registry | `acrterminus<env><suffix>` |
| AKS cluster | `aks-terminus-<env>-<region>` |
| Application Gateway | `agw-terminus-<env>-<region>` |
| Front Door profile | `afd-terminus-<env>-global` |
| Azure Monitor workspace | `amw-terminus-<env>-global` |

A deterministic six-character suffix is derived from a hash of the subscription ID and base name. This helps maintain globally unique names while keeping names consistent across destroy-and-rebuild cycles.

Short environment and region codes are used to stay within Azure resource naming limits.

## Tags

Tags are defined centrally in `locals.tf` and applied to resources that support Azure tagging.

The standard tags are:

- `project`
- `env`
- `owner`
- `managed-by`

Centralising the tags helps maintain consistent resource metadata across the deployment.

Some Azure resources, including diagnostic settings and role assignments, do not support tags. These are excluded from the required-tag policy check.

## Decisions and accepted findings

The infrastructure includes several deliberate design and implementation decisions.

**Networking and platform services**

- The deployment uses a global layer for shared resources and regional modules for region-specific infrastructure.
- Private DNS zones and private endpoints provide private connectivity to platform services.
- Log Analytics public ingestion and query access remain at their defaults while private connectivity is still being developed.
- Azure Container Registry uses the Premium tier and is geo-replicated across the configured regions.
- The Log Analytics workspace uses 30-day retention.

**Terraform provider behaviour**

The AzureRM provider features are explicitly configured for selected resource types:

- Key Vault soft-delete purge and recovery behaviour supports the development destroy-and-rebuild workflow.
- Resource Group deletion protection helps prevent accidental deletion when unmanaged resources remain.
- Log Analytics permanent deletion allows workspace names to be reused after destruction.

The AI Services account relies on the AzureRM provider's default purge behaviour rather than an explicitly configured purge setting.

**Data services**

- PostgreSQL Flexible Server uses version 16 and Microsoft Entra authentication.
- Password authentication is disabled.
- Seven databases are configured, and the `vector` extension is allow-listed.
- Azure Managed Redis uses TLS, has access keys disabled and has public network access disabled.
- Redis high availability is disabled in the development environment.

**AI services**

The AI Services account uses the `gpt-5-mini` model and `text-embedding-3-small` embeddings, with deployment capacity configured through Terraform.

An initial attempt to deploy `gpt-4o-mini` failed because of a model deprecation error. It was replaced with `gpt-5-mini`, which deployed successfully.

**Operations VM**

An operations VM is deployed in each region without a public IP.

Each VM uses a system-assigned managed identity and SSH public-key authentication. The VMs provide an administrative access path to private resources and private AKS clusters.

**AKS**

- The clusters use the Free tier, which does not include an uptime SLA. This is a cost-conscious choice for the development environment.
- The AKS API servers are private.
- Microsoft Entra ID and Azure RBAC are used for cluster access.
- Local accounts are disabled.
- The control-plane identity and its Network Contributor role on the AKS subnet are managed inside the AKS module.
- The AI node pool scales from zero and uses the `workload=ai:NoSchedule` taint so that only workloads with the appropriate toleration can schedule there.

**Application Gateway and Front Door**

- Application Gateway uses the `AppGwSslPolicy20220101S` TLS policy.
- Azure Front Door provides the public entry point to the regional gateways.
- The gateway certificate is stored in Key Vault and accessed through the configured identity and private connectivity.

**Monitoring and observability**

- Grafana and the Azure Monitor workspace have public access disabled.
- Dashboards are not publicly accessible until an appropriate private access path is provided.
- Container Insights is configured inside the AKS module.
- The Prometheus configuration access endpoint is available only in the workspace's region. The Sweden Central cluster uses the data collection rule without that endpoint association.
- Live Prometheus data flow from Sweden Central has not been verified.

**Bastion**

Azure Bastion is configured as Premium and private-only, controlled by the `enable_bastion` variable, which defaults to `false`.

It has not been applied as part of the deployed environment.

**Other implementation decisions and limitations**

- Redis diagnostic settings send metrics only because the Redis service rejected the `allLogs` category group.
- Application Gateway Ingress Controller (AGIC) is not enabled. Enabling it after the gateway and certificate are available is expected to be an in-place update, but this has not been tested.
- PostgreSQL in Sweden Central uses a region-specific General Purpose SKU because the initial Burstable SKU was unavailable.
- The operations VM currently has broader permissions than necessary, including AKS RBAC Cluster Admin and Key Vault officer roles. Narrower permissions remain a planned improvement.

## Quality checks

The repository uses pre-commit hooks to run Terraform and security checks.

Run the checks with:

```bash
pre-commit run --all-files -c infra/.pre-commit-config.yaml
```

The checks include:

- Terraform formatting and validation.
- TFLint.
- terraform-docs.
- Checkov.
- The Conftest policy gate.

Checkov findings are reviewed rather than automatically ignored. Some findings are accepted because of development-environment cost constraints, exercise requirements, implementation limitations or checks that cannot fully interpret the Terraform configuration.

Examples include:

| Finding category | Reason for acceptance |
|---|---|
| Redundancy and backup settings | Development data is rebuildable, so some additional redundancy and backup features were not implemented. |
| Registry scanning and signing | The registry does not yet contain images. Image signing and scanning are planned for later project stages. |
| Storage logging and hardening | Additional diagnostic settings and storage hardening remain planned improvements. |
| Key management | Microsoft-managed keys are accepted for the development environment. |
| AKS Free tier | The Free tier is a deliberate cost choice and has no uptime SLA. |
| AKS upgrade settings | Automatic upgrades are not enabled because they could change the cluster outside Terraform management. |
| Azure Policy add-on | The add-on is a stretch goal and is not currently implemented. |
| Test workload findings | Some findings apply to temporary test workloads rather than production application workloads. |

Some Checkov findings are false positives caused by resources being created through generic modules or separate association resources that the scanner cannot fully follow. These are reviewed against the Terraform configuration and additional validation.

CKV_AZURE_218, relating to the Application Gateway TLS policy, was fixed rather than accepted.

Accepted findings should not be interpreted as proof that the affected controls are fully implemented. They represent known trade-offs or outstanding work in the current project state.

## Policy gates

The project uses Conftest and Rego policies to evaluate Terraform plans before deployment.

The policy rules are stored in `infra/policy/` and cover:

| Rule | What it blocks |
|---|---|
| Public network access | Resources with public network access enabled |
| Private AKS | Clusters that are not private or have local accounts enabled |
| Required tags | Resources missing `project`, `env`, `owner` or `managed-by` tags |
| ACR admin user | Container registries with the admin user enabled |
| NSG inbound rules | Unapproved inbound access to the Application Gateway subnet and internet-sourced inbound rules on other subnets |

The policy tests can be run with:

```bash
conftest verify --policy infra/policy
```

The plan validation script can be run with:

```bash
infra/policy/check-plan.sh
```

The script evaluates the Terraform plan for the selected workspace against the policy rules.

It also runs as a pre-commit hook. A commit is stopped when the plan violates the defined policies.

This introduces an automated policy check into the infrastructure workflow rather than relying only on manual review.

## Private networking

Private DNS zones and private endpoints are configured to provide private connectivity to the platform services.

The configured private DNS zones cover:

- PostgreSQL.
- Azure Managed Redis.
- Key Vault.
- Blob Storage.
- Azure Container Registry.
- Azure OpenAI.
- Cognitive Services.
- Azure AI Services.

The private endpoint module is reusable. It receives the target resource ID, service subresource name and DNS zone information.

Each region has private endpoints for Key Vault, Blob Storage, PostgreSQL, Redis, AI Services and the Container Registry.

ACR private connectivity also includes the registry and regional data endpoint DNS requirements. AI Services uses the relevant AI DNS zones.

Private connectivity is checked using:

```bash
../scripts/smoke-private.sh
```

The script runs checks from the operations VM in each region. It verifies private DNS resolution and TCP connectivity to the relevant service ports.

| Service | Port |
|---|---:|
| PostgreSQL | 5432 |
| Redis | 10000 |
| Key Vault | 443 |
| Blob Storage | 443 |
| AI Services | 443 |
| Container Registry | 443 |

Successful DNS resolution and TCP connectivity demonstrate network reachability from the operations VM. They do not, by themselves, prove that an authenticated data-plane operation succeeds.

## Working with the private clusters

The AKS API servers have no public address. Direct `kubectl` access from a laptop is therefore not available through the public internet.

Two access paths are provided:

- **Azure Kubernetes Service command invoke:** `az aks command invoke` runs commands inside the cluster network.
- **Operations VM:** The VM in each region provides an administrative environment with Azure CLI, Docker, `kubectl` and `kubelogin`. It authenticates using its managed identity.

Local AKS accounts are disabled. Access is provided through Microsoft Entra ID and Azure RBAC.

Role assignments for the user and operations VM are managed in the root Terraform configuration.

## Troubleshooting

The following issues were encountered during implementation and deployment.

- **Subnet creation connection resets:** Initial applies reported transient connection resets while creating subnets. One subnet existed in Azure but was missing from Terraform state, so it was imported into the correct module resource address. Subsequent applies completed successfully. Later applies used reduced parallelism, and the issue did not recur, although the cause was not confirmed.

- **PostgreSQL SKU availability:** Azure rejected the initial PostgreSQL SKU in East US 2 with a `SkuNotAvailable` error. The SKU was changed to a per-region setting because capacity and availability differ between regions and subscriptions.

- **AI model deployment:** The initial `gpt-4o-mini` deployment attempt failed with a model deprecation error. The deployment was changed to `gpt-5-mini`, which deployed successfully.

- **PostgreSQL Entra administrator deletion order:** During destroy, Azure rejected deletion of the Entra administrator because its database role still owned dependent objects. An explicit Terraform dependency was added to enforce the required resource ordering.

- **Private connectivity checks:** PostgreSQL connection attempts from the laptop timed out, which was consistent with public access being disabled. A Key Vault HTTP 401 response indicates an authentication failure, not proof that public network access is blocked. Network restrictions must be checked separately from authentication.

- **AKS provider registration:** The first cluster apply failed because `Microsoft.ContainerService` was not registered for the subscription. Registering the required Azure resource providers resolved the issue.

- **PostgreSQL capacity in Sweden Central:** The initial Burstable SKUs repeatedly failed because of regional capacity constraints. A General Purpose SKU was selected through the region-specific `postgres_sku` configuration. Capacity can still vary, so deployment failures may require a retry or a different available SKU.

- **Redis diagnostic settings:** Azure rejected the `allLogs` category group for Redis. The configuration was changed to send metrics only.

- **Prometheus endpoint region:** The Sweden Central cluster could not associate with the configuration access endpoint because the workspace endpoint was in East US 2. The association was restricted to clusters in the workspace's region.

- **Unexpected AKS node-pool plan changes:** The provider added a default `upgrade_settings` block. Declaring `max_surge = "10%"` on the pools removed the unexpected plan change.

- **Missing variables in staging or production:** When a variable is added to the development configuration, the corresponding staging and production tfvars files must also be updated. Otherwise, Terraform prompts for the missing value during planning.

- **Stale Terraform state lock:** Interrupting a Terraform operation can leave a state lock behind. Confirm that no Terraform process is still running before using `terraform force-unlock`.

- **Pre-commit modifies a file:** Terraform formatting and terraform-docs can update files during a commit. When a hook modifies a staged file, stage the updated file and commit again.

- **Certificate DNS records:** DNS challenge records must use the correct record name for the domain provider. Verify that the TXT record has propagated before allowing Certbot to continue.

---

**Project status**

The development infrastructure has been deployed across East US 2 and Sweden Central. Terraform modules, private networking, AKS, identity integration, monitoring components, policy gates and validation scripts form the current implementation.

Staging and production configurations are defined but have not been applied.

Some features and validations remain outstanding, including live verification of Sweden Central Prometheus data flow, AGIC enablement, narrower operations VM permissions, and additional monitoring and security hardening.
