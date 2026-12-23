#!/usr/bin/env bash
# Runs on the ops VM through run-command.
# $1 registry name, $2 cluster resource group, $3 cluster name, $4 subscription ID
set -euo pipefail
export HOME=/root
echo "--- cloud-init"; cloud-init status
echo "--- tools"; docker --version; kubectl version --client; kubelogin --version; az version --query '"azure-cli"' -o tsv
echo "--- sign in with the VM's managed identity"
az login --identity --allow-no-subscriptions --output none
az account set --subscription "$4"
echo "--- registry login"
az acr login --name "$1"
echo "--- cluster credentials and nodes"
az aks get-credentials --resource-group "$2" --name "$3" --overwrite-existing
kubelogin convert-kubeconfig -l msi
kubectl get nodes -o wide
