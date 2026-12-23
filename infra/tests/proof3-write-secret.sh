#!/usr/bin/env bash
# Runs on the ops VM through run-command. $1 is the Key Vault name.
set -euo pipefail
az login --identity --allow-no-subscriptions --output none
# The value is generated here and never printed or saved: only the secret ID is shown
az keyvault secret set --vault-name "$1" --name proof3-secret --value "$(openssl rand -hex 16)" --query id --output tsv