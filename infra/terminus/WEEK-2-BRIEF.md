ADVANCED DEVOPS PROGRAMME · MODULE 1
Week 2: Terminus 
Multi-Environment 
Foundation
DUE
Sunday, 23:59 WAT (22:59 UTC)
PLAN FOR
10–12 hours
This week you take Terminus from one environment in one region to 
three environments across two regions, from the same modules. You 
also add the services Terminus stores data in, all reachable only through 
private endpoints. Due Sunday at 23:59 WAT (22:59 UTC), at the end of 
Week 2. Plan for 10–12 hours.
01 The situation
Last week’s foundation has a network and three PaaS resources that nothing can 
reach. Terminus needs more:
Data and AI services: PostgreSQL, Redis and Azure AI Foundry, each connected 
to the VNet through a private endpoint, with private DNS so names resolve to 
private IPs from inside the network.
Three environments: dev, staging and prod, built from exactly the same 
modules and differing only in their tfvars. If staging needs a code change that
prod doesn’t get, the structure has failed.
Two regions: each environment runs in East US 2 and Sweden Central, from the 
same module calls repeated per region, with a small global layer shared 
between them.
Terminus target architecture, two regions
This week builds the network and data layers of both regions. Week 3 adds the 
clusters, the gateways and Front Door on top.
There are no passwords anywhere. Every service you add has key 
and password authentication turned off.
02 What to build
Regions: for_each and a global layer
Every regional module call gets for_each . In the root module, give each 
regional module call for_each over a regions map in tfvars, and pass IDs 
between modules in the same region by key, for example 
module.network[each.key].vnet_id . Keep the module tree flat: the root calls every 
module, and no module calls another. Use moved blocks so your existing 
regional resources plan as moves, not destroys.
A global layer in its own resource group, rg-terminus-<env>-global , with module 
calls that have no for_each . Move ACR here, geo-replicated to every region in 
the map, and Log Analytics, shared by both regions. Terraform can’t change a 
resource’s group in place, so these two are replaced. They should be the only 
replacements your refactor plan shows.
Six new modules, called once per region
Module Requirements
private-dns One private DNS zone per service type, linked to the region’s VNet: 
privatelink.postgres.database.azure.com , 
privatelink.redis.azure.net , privatelink.vaultcore.azure.net , 
privatelink.blob.core.windows.net , privatelink.azurecr.io , and 
the three AI zones ( privatelink.openai.azure.com , 
privatelink.cognitiveservices.azure.com , 
privatelink.services.ai.azure.com )
private-endpoint Generic, reused for every service: target resource ID, subresource 
name, and the DNS zone(s) to register in. Endpoints live in snet￾private-endpoints
postgres PostgreSQL Flexible Server 16, the seven Terminus databases, vector 
allow-listed. Public access disabled. Microsoft Entra authentication
only: password authentication off, with you as the Entra administrator
redis Azure Managed Redis, smallest SKU. TLS only, access keys off, public 
access disabled
ai-foundry An Azure AI Foundry (AI Services) account with gpt-4o-mini and 
text-embedding-3-small deployed at small capacity. Key 
authentication off, public access disabled
ops-vm One small Linux VM in snet-ops , with no public IP and a system￾assigned managed identity. It’s how you test from inside the network
Every PaaS resource gets a private endpoint in its region: Key Vault, storage (blob), 
Postgres, Redis and AI Foundry. ACR gets one in each region.
Environments and address spaces
Each tfvars file holds the environment’s settings and its regions map. The network 
module derives the five subnets from each region’s /16 with cidrsubnet() , so the 
subnet layout lives in one place.
Environment East US 2 ( eus2 ) Sweden Central ( swc )
dev 10.10.0.0/16 10.20.0.0/16
staging 10.11.0.0/16 10.21.0.0/16
prod 10.12.0.0/16 10.22.0.0/16
The address spaces never overlap, so any two VNets could be peered later. The 
tfvars files differ only in values a real team would vary: names, address spaces, SKUs 
and capacity. If you’re tempted to write if environment == "prod" inside a module, 
add a variable instead.
Apply dev in both regions. Plan staging and prod , but don’t apply them.
03 Rules
Every Week 1 rule still applies. This week adds five:
One module set, no copies. Every environment and region calls the same 
modules. No environment-specific .tf files.
A change to one region’s values plans as changes to that region only.
No passwords or keys. Postgres password authentication, Redis access keys 
and AI Foundry key authentication are all off.
Private endpoints only. No firewall exceptions for your IP, not even “just 
for testing”.
Prod is planned, not applied.
04 Prove it
1 The refactor was safe.
Before applying the refactor to your existing dev environment, capture the 
plan: every regional resource shows as a move, and only ACR and Log 
Analytics are replaced.
2 Private from inside, closed from outside.
Write infra/scripts/smoke-private.sh . It uses az vm run-command invoke to run 
checks on each region’s ops VM, so you never log in to it. For each PaaS 
service, in each region:
inside the VNet, the hostname resolves to an IP in that region’s snet￾private-endpoints
inside the VNet, a TCP connection to the service’s port succeeds: 5432 for 
Postgres, 10000 for Redis, 443 for the rest
Then show the outside view from your laptop: the Postgres hostname refuses 
or times out, and Key Vault returns a public-access-disabled error.
3 Three environments, two regions, one module set.
Show dev applied in both regions with smoke.sh and smoke-private.sh 
passing, clean plans for staging and prod , and a diff of two tfvars files that 
differs only in values.
4 Still rebuilds identically.
Destroy dev , apply it again, and get No changes from the next plan, with 
both regions and the global layer included.
5 The guard still works.
A staging plan with -var-file=tfvars/prod.tfvars fails on the precondition.
05 What to submit
Tag your commit week-02 , push the tag, and post its link in the submissions 
channel. The commit must contain the six new modules (each with a generated 
README), the updated root module with its moved blocks, all three tfvars files, 
smoke-private.sh , an updated infra/README.md , and submissions/week-02.md . Put 
the evidence for all five proofs and your cost log in submissions/evidence/week-02/ .
Answer these four questions in a few sentences each:
Trace one request from the ops VM to Postgres: where is the name resolved, to 
what, and what breaks if the private DNS zone isn’t linked to the VNet?
Your refactor moved resources to new addresses without destroying them. 
What would have happened without moved blocks, and when would you use 
terraform state mv instead?
You used for_each over a map for regions. What would go wrong if you’d used 
count over a list, and then removed the first region?
Terraform still created and configured resources whose public access is disabled.
Which operations kept working, which would have failed, and why?
06 How it’s marked
A pass is 70%.
Criterion Weight This week, a reviewer checks
Correctness and 
reproducibility
30% Every PaaS service resolves privately and connects from 
inside both regions. dev is applied in both regions; 
staging and prod plan cleanly. dev rebuilds to 
No changes.
Engineering 
judgement
30% A flat module tree with a clean regional and global split. A 
refactor done with moved blocks. One generic private￾endpoint module. Subnets derived, not repeated. Answers 
that show you understand private DNS, resource 
addressing and the control and data planes.
Security and 
operability
20% No public access, no IP firewall exceptions. Password and 
key authentication off. The ops VMs have no public IP. The 
guard works across workspaces.
Evidence and 
documentation
20% All five proofs. READMEs for the new modules. An updated 
root README and cost log.
07 Hints
moved blocks need the new address exactly, including the for_each key: 
module.network["eus2"] , not module.network .
Redis has moved on. Microsoft is retiring Azure Cache for Redis in favour of 
Azure Managed Redis. Check which Terraform resource your provider version 
offers; azapi is the fallback.
Models need a region and quota. Check that both models are available in both 
regions, and what quota you have, before your first apply.
Subresource names aren’t guessable. Every private endpoint needs its target’s
subresource name, and they differ by service. Look each one up.
Some endpoints need more than one DNS record. ACR registers a registry 
record and a data record per replica region. AI Foundry needs all three AI zones.
Entra-only Postgres still lets Terraform create databases and server parameters, 
because those go through Resource Manager. Only logging in to the database 
needs Entra.
run-command is slow and minimal. Use getent hosts and bash’s /dev/tcp for 
checks rather than installing tools.
08 Cost guidance
Two regions double everything that bills by the hour: Postgres, Redis and 
the ops VMs. AI model deployments on pay-per-token pricing cost nothing 
while idle. Destroy dev at the end of every session, and never apply staging 
or prod .
09 Stretch goals
Log in to Postgres from an ops VM using its managed identity and an 
Entra token.
Write a terraform test for the private-endpoint module.
In most organisations, private DNS zones live once in a central hub network 
rather than per region. Write a short note on what would change in your design 
if they did.
Teleios · Advanced DevOps Programme Week 2: Terminus Multi-Environment Foundation