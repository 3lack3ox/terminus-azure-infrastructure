environment        = "dev"
owner              = "jason"
log_retention_days = 30

regions = {
  eus2 = {
    location      = "eastus2"
    address_space = "10.10.0.0/16"
    postgres_sku  = "B_Standard_B2s"
  }

  swc = {
    location      = "swedencentral"
    address_space = "10.20.0.0/16"
    postgres_sku  = "GP_Standard_D2ds_v5"
  }
}

admin_ssh_public_key      = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBdtXurwe2z1LBwQprIM7RcaHMPCR7PPKey+NS8RFQfz Jason@Xoryn.local"
principal_name            = "projectsx.dos_gmail.com#EXT#@projectsxdosgmail.onmicrosoft.com"
global_region             = "eus2"
databases                 = ["orders", "dispatch", "tracking", "pricing", "documents", "support", "portal"]
high_availability_enabled = false

services = [
  "portal",
  "orders",
  "dispatch",
  "tracking",
  "pricing",
  "document-ai",
  "support-assistant"
]

domain_name = "dev.3lack3ox.space"