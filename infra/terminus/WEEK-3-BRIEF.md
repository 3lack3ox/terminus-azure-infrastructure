ADVANCED DEVOPS PROGRAMME · MODULE 1
Week 3: Terminus 
Cluster & 
Hardened Baseline
DUE
Sunday, 23:59 WAT (22:59 UTC)
PLAN FOR
12 hours
This week finishes Terminus’s infrastructure. In both regions you add a 
private AKS cluster, an Application Gateway, an identity for every 
service, monitoring, and a CI runner, then put Azure Front Door in front 
of everything. Policy gates stop Terraform applying an unsafe plan. It’s 
the last Terraform week before Module 2, and your first marked agent 
review. Due Sunday at 23:59 WAT (22:59 UTC), at the end of Week 3. Plan 
for 12 hours; cluster builds are slow.
01 The situation
Both regions have a network, data services and private endpoints. What’s missing is 
somewhere to run Terminus, and a way in:
a private AKS cluster per region that nobody can reach from the internet
an Application Gateway per region, reachable only from Front Door
Azure Front Door as the single public entry point, routing users to the closest
healthy region
an identity for every service, so nothing needs a secret
enough monitoring to see what’s happening
a CI runner inside each region’s network, ready for Week 4’s pipeline
The platform team also wants a safety net. Someone, eventually, will flip 
public_network_access_enabled to true “just to test something”. This week you 
make sure Terraform refuses to apply that plan before anyone has to catch it 
in review.
By Sunday, your dev environment matches both pages of the 
architecture diagram, ready for Module 2 to deploy into. Module 2 
doesn’t touch Terraform, so anything the clusters will need has to 
exist by the end of this week.
02 What to build
New modules in each region
Module Requirements
aks Private cluster: no public API server. Azure CNI Overlay in snet-aks , 
with outbound traffic through the NAT Gateway. Network policy 
enforced by Azure CNI powered by Cilium (it must be chosen at 
creation). Local accounts off, with Microsoft Entra ID and Azure RBAC 
for Kubernetes. OIDC issuer and workload identity on. Key Vault 
secrets provider add-on on. Three node pools: system (CoreDNS and 
add-ons), workload (autoscaling, for the Terminus services and NATS) 
and ai (autoscaling from 0, tainted workload=ai:NoSchedule , for 
document-ai). The kubelet identity has AcrPull on the global ACR
app-gateway Application Gateway WAF v2 in snet-appgw , with a WAF policy in 
Prevention mode and the AGIC add-on connecting it to the cluster. It 
accepts traffic only from Front Door: the snet-appgw NSG allows 443 
only from the AzureFrontDoor.Backend service tag, and a WAF 
custom rule rejects requests without your Front Door profile’s X-
Azure-FDID header
identity One user-assigned managed identity per Terminus service, federated 
to its Kubernetes service account ( terminus namespace, named after 
the service). Each gets only the roles its service needs, for example 
Storage Blob Data Contributor for document-ai and Cognitive 
Services OpenAI User for the two AI services
monitoring Container Insights to the global Log Analytics workspace. Diagnostic 
settings sending App Gateway, Key Vault, Postgres and Redis logs 
there too
bastion Azure Bastion in AzureBastionSubnet , behind an enable_bastion 
variable that defaults to false . You’ll operate without it
The ops VM becomes a CI runner host. Its cloud-init installs Docker, the Azure CLI, 
kubectl and kubelogin . Its managed identity gets AcrPush on the global ACR and 
an AKS RBAC role that lets it deploy to its region’s cluster. You’ll register it with 
GitHub in Week 4.
New modules in the global layer
Module Requirements
front-door Front Door Premium with a WAF policy in Prevention mode. One 
origin group with both regions’ App Gateways as origins, equally 
weighted. A health probe on /api/identity/ready , with interval and 
sample settings chosen for failover in under a minute. You’ll measure 
how close you got in Week 5
observability The Azure Monitor workspace (managed Prometheus) with a data 
collection rule for both clusters, and Azure Managed Grafana with 
read access to it and to Log Analytics
Policy gates
Add infra/policy/ : policy-as-code rules in Rego for Conftest (or Checkov custom 
policies) that run against terraform show -json of a plan, as a pre-commit hook now 
and in CI from Week 10. The plan is rejected if:
any resource sets public network access to enabled
an AKS cluster isn’t private, or has local accounts enabled
any resource is missing one of the four required tags
ACR’s admin user is enabled
an NSG rule allows inbound traffic from anywhere other than the 
AzureFrontDoor.Backend and GatewayManager service tags (and the Azure load 
balancer) to the App Gateway subnet, or any inbound internet traffic elsewhere
Apply dev in both regions. Plan staging and prod .
03 Rules
Every earlier rule still applies. This week adds four:
No public API servers, ever. Operate the clusters with az aks command invoke , or 
kubectl on an ops VM.
Front Door is the only way in. The only other public IPs are the App Gateways’ 
frontends (locked to Front Door) and the NAT Gateways’ outbound IPs.
No hand-made Kubernetes secrets. Anything a pod needs from Key Vault 
arrives through workload identity and the secrets provider.
Policy gates run on every plan. You can’t override one; change the code, or 
change the policy in a commit that explains why.
04 Prove it
1 Both clusters are private and healthy.
Show that az aks show reports private clusters with no public FQDN and local 
accounts disabled. Through az aks command invoke , show all three node pools 
and the taint on the ai pool, in both regions.
2 One way in.
List every public IP across the environment. Show a request sent straight to 
an App Gateway’s IP being rejected, and a request through the Front Door 
endpoint reaching an App Gateway. Until Week 4 deploys something, the 
gateway answers with an error of its own, and Front Door reports both origins 
unhealthy. That’s expected; note it.
3 Identity instead of secrets.
From an ops VM, write a test secret to its region’s Key Vault using the VM’s 
managed identity. Then run a test pod with a federated service account that 
mounts that secret through the secrets provider, and print it. The secret’s 
value must appear nowhere before the pod reads it.
4 The policy gate stops an unsafe plan.
On a throwaway branch, enable public network access on the storage 
account. Show the plan, then the gate rejecting it, naming the rule and the 
resource. Do the same for one other rule.
5 The runners are ready.
On each ops VM, through run-command , sign in with the managed identity, log 
in to ACR, and list the region’s nodes with kubectl . That’s everything Week 
4’s pipeline needs.
6 Still rebuilds.
Destroy dev , apply it again, and get No changes from the next plan.
05 Your first agent review
This is the first half of the agent-review grade. Ask an AI coding agent to write one 
non-trivial piece of this week’s work, such as the aks module, the front-door 
module, or a policy rule. Then review it the way a senior engineer reviews a junior’s 
pull request, using the agent review template in the Student Handbook, in 
submissions/week-03-agent-review.md .
Pick output that mattered. A review that only finds formatting problems, or only 
praises the output, scores poorly. Good reviews usually find something the agent 
got confidently wrong, such as a deprecated argument, a missing role assignment, 
an insecure default, or a resource that works but can’t be rebuilt.
06 What to submit
Tag your commit week-03 , push the tag, and post its link in the submissions 
channel. The commit must contain the new modules (each with a generated 
README), infra/policy/ with the pre-commit hook that runs it, any test manifests 
you used in infra/tests/ , submissions/week-03.md and submissions/week-03-agent￾review.md . Put the evidence for all six proofs, the clean staging and prod plans, and 
your cost log in submissions/evidence/week-03/ .
Answer these four questions in a few sentences each:
Your policy gate checks the plan, not the code. What can it catch that a static 
scanner like Checkov can’t, and the other way round?
Walk through how the test pod got a token for Key Vault, step by step, without a 
secret existing anywhere.
Which settings decide how quickly Front Door stops sending traffic to a failed 
region, and what values did you choose? What’s the cost of making them 
more aggressive?
You can’t reach any API server from your laptop. What would you set up so a 
team of five could operate these clusters day to day?
07 How it’s marked
The project is marked on the Student Handbook’s four criteria; the agent review is 
marked separately. A pass is 70%.
Criterion Weight This week, a reviewer checks
Correctness and 
reproducibility
30% Private, healthy clusters with three correctly configured 
pools in both regions. Front Door is the only working entry. 
Workload identity reads a Key Vault secret. Runners can 
push and deploy. dev rebuilds to No changes.
Engineering 
judgement
30% Least-privilege roles per identity. Sensible pool sizing and 
autoscaling. Front Door probe settings you can defend. 
Precise policy rules. Strong answers.
Security and 
operability
20% No public API servers, no local accounts, no unexpected 
public IPs. WAF in Prevention mode in both places. No 
hand-made secrets. Logs flowing to Log Analytics.
Evidence and 
documentation
20% All six proofs. READMEs for the new modules. Each policy 
rule documented: what it blocks and why. The cost log.
The agent review is marked on whether you found something that mattered, how 
you caught it, and whether your fix was right.
08 Hints
App Gateway v2 needs its own inbound rules. Its subnet must allow the 
GatewayManager service tag on ports 65200–65535 and the Azure load balancer, 
or the gateway won’t provision.
NAT before the cluster. With outbound type set to a user-assigned NAT 
Gateway, the NAT association on snet-aks must exist before the cluster. 
Terraform can’t infer that from references alone.
AGIC needs permissions. The add-on’s identity, created for you in the node 
resource group, needs roles on the gateway and its subnet. Find it rather than 
guessing its name.
Entra RBAC applies to you too. To use az aks command invoke , you need an AKS 
RBAC role on the cluster, assigned by Terraform like everything else.
kubelogin has a managed identity mode. The runners use it to get cluster 
credentials with no stored secret.
User pools scale to zero; the system pool can’t. Keep the system pool small 
and the ai pool at zero until Week 4.
Conftest reads JSON. Write rules against resource_changes[].change.after , and 
test them on sample plans before trusting them.
09 Cost guidance
This is the most expensive week so far: two AKS clusters, two App Gateway 
WAF v2 instances, Front Door Premium’s base fee and Managed Grafana all 
bill by the hour. Creating or destroying a cluster takes 10 to 15 minutes each 
way, so plan your sessions around that. Use small VM sizes, keep the ai pools 
at zero nodes and Bastion off, and destroy dev at the end of every session.
10 Stretch goals
Enable the Azure Policy add-on for AKS in audit mode with the pod security 
baseline, and report what it would flag.
Add a Front Door WAF custom rule that rate-limits a single client IP, and prove 
it triggers.
Write unit tests for your policy rules with conftest verify , using a passing and a 
failing sample plan for each.
Teleios · Advanced DevOps Programme Week 3: Terminus Cluster & Hardened Baseline