# Runbook : déployer et nettoyer le lab

## Prérequis

| Besoin | Détail |
| :--- | :--- |
| Abonnement Azure | *Azure for Students* ou essai gratuit ; régions autorisées à vérifier (ex. `spaincentral`) |
| Tenant M365 / Entra | Essais **Entra ID P2** et **M365 E5** (Intune, Purview) — droits d'administrateur général |
| Outils | Azure CLI, navigateur, poste Linux/Kali pour l'administration, un poste Windows 11 (VM) |
| Dépôt | `git`, `python3`, `exiftool` (pour supprimer les métadonnées des captures ; voir [hygiène du dépôt](./repo-hygiene.md)) |

## Ordre de déploiement

| Étape | Module | À faire | Contrôle de fin d'étape |
| :-: | :--- | :--- | :--- |
| 1 | 00 | Budget + alertes **avant tout**, Resource Groups, Azure Policy | Alerte de coût reçue en test |
| 2 | 01 | Comptes (break-glass, admin, test), PIM, Named Locations, CA01→CA05 en *report-only* puis activation | Connexion admin OK, break-glass testé |
| 3 | 02 | Intune, conformité, blocage USB, Autopilot, MAM, DLP | Poste conforme dans Intune |
| 4 | 03 | VNets + peering, NSG, VMs, puis **Firewall + UDR + NAT** (session courte) | `curl` 200 vs 470 |
| 5 | 04 | Key Vault (RBAC), identité managée, Private Endpoint, DNS privé | Secret lu via IP privée |
| 6 | 05 | Log Analytics, Diagnostic Settings, Sentinel, règles KQL, Defender, Arc | Alerte de test déclenchée |
| 7 | 06 | Rejouer les 5 scénarios, capturer les preuves | Tableau des résultats complété |
| 8 | 07 | Terraform + pipeline OIDC | `plan` vert sans secret |

Avant d'activer une politique d'accès conditionnel, la tester en **mode rapport seul** et vérifier que le compte break-glass en est exclu.

## Exporter et publier proprement

```bash
./scripts/export-azure.sh      # exporte la config (sans secrets) vers exports-raw/ puis pseudonymise
./scripts/check-repo.sh        # échoue s'il reste GUID, e-mail, IP publique ou motif de secret
```

## Nettoyage (réduire les coûts)

```bash
# Désallouer les VMs (le disque reste facturé)
az vm deallocate --ids $(az vm list -g rg-zt-hub -o tsv --query "[].id")
az vm deallocate --ids $(az vm list -g rg-zt-spoke-prod -o tsv --query "[].id")

# Supprimer le Firewall et ses IP publiques en fin de session
az network firewall delete -g rg-zt-hub -n fw-zt-hub

# Tout démonter
az group delete -n rg-zt-spoke-prod --yes --no-wait
az group delete -n rg-zt-hub --yes --no-wait
az group delete -n rg-zt-secops --yes --no-wait
az group delete -n rg-zt-intune --yes --no-wait
```

Vérifier ensuite **Cost Management** et l'absence d'IP publiques orphelines.
