#!/usr/bin/env bash
# Exporte la configuration (sans secrets) vers exports-raw/<etape>/, puis lance la pseudonymisation.
# Prerequis : az login. Variables optionnelles pour Sentinel :
#   RG_SECOPS=rg-zt-secops WS_NAME=<nom-du-workspace> ./scripts/export-azure.sh
# Chaque commande est "best effort" : une erreur n'arrete pas le script.
set +e
cd "$(dirname "$0")/.." || exit 1
RAW=exports-raw
mkdir -p "$RAW"/{00-scoping,01-identity-entra,03-network-hub-spoke,04-data-private-endpoints,05-secops-monitoring}

echo "== Gouvernance =="
az policy assignment list -o json > "$RAW/00-scoping/policy-assignments.json"
az role assignment list --all -o json > "$RAW/00-scoping/role-assignments.json"

echo "== Reseau =="
az network vnet list -o json > "$RAW/03-network-hub-spoke/vnets.json"
az network nsg list -o json > "$RAW/03-network-hub-spoke/nsgs.json"
az network route-table list -o json > "$RAW/03-network-hub-spoke/route-tables.json"
az network nat gateway list -o json > "$RAW/03-network-hub-spoke/nat-gateways.json"
az network firewall list -o json > "$RAW/03-network-hub-spoke/firewalls.json"
for row in $(az network vnet list --query "[].{n:name,g:resourceGroup}" -o tsv | tr '\t' ','); do
  n=${row%%,*}; g=${row##*,}
  az network vnet peering list -g "$g" --vnet-name "$n" -o json > "$RAW/03-network-hub-spoke/peerings-$n.json"
done
for row in $(az network firewall policy list --query "[].{n:name,g:resourceGroup}" -o tsv | tr '\t' ','); do
  n=${row%%,*}; g=${row##*,}
  az network firewall policy show -n "$n" -g "$g" -o json > "$RAW/03-network-hub-spoke/firewall-policy-$n.json"
  az network firewall policy rule-collection-group list --policy-name "$n" -g "$g" -o json > "$RAW/03-network-hub-spoke/firewall-rules-$n.json"
done

echo "== Donnees et prives =="
az network private-endpoint list -o json > "$RAW/04-data-private-endpoints/private-endpoints.json"
az network private-dns zone list -o json > "$RAW/04-data-private-endpoints/private-dns-zones.json"
az keyvault list -o json > "$RAW/04-data-private-endpoints/key-vaults.json"

echo "== Detection =="
az security pricing list -o json > "$RAW/05-secops-monitoring/defender-plans.json"
if [ -n "$RG_SECOPS" ] && [ -n "$WS_NAME" ]; then
  SUB=$(az account show --query id -o tsv)
  az rest --method get --url "https://management.azure.com/subscriptions/$SUB/resourceGroups/$RG_SECOPS/providers/Microsoft.OperationalInsights/workspaces/$WS_NAME/providers/Microsoft.SecurityInsights/alertRules?api-version=2023-02-01" \
    > "$RAW/05-secops-monitoring/sentinel-analytic-rules.json"
fi

echo "== Entra (peut echouer selon les consentements : sinon Graph Explorer) =="
az rest --method get --url "https://graph.microsoft.com/v1.0/identity/conditionalAccess/policies" \
  > "$RAW/01-identity-entra/conditional-access-policies.json"

echo "== Pseudonymisation =="
python3 scripts/sanitize.py
echo "Relis les fichiers dans <etape>/exports/ puis lance scripts/check-repo.sh avant de commiter."
