# 00 — Cadrage, gouvernance & FinOps (`00-scoping`)

> **Pilier Zero Trust : gouvernance** — poser le périmètre, les garde-fous et le budget *avant* de déployer quoi que ce soit.

## 🎯 Objectifs

1. **Segmenter** les ressources par fonction (Hub, Spoke Production, SecOps, Endpoints) via des *Resource Groups* dédiés.
2. **Prévenir** les dérives avec Azure Policy (initiative `ASC Default` + refus de l'accès public aux Key Vault) — voir aussi [ADR-0001](../docs/adr/0001-regions-et-politique.md) pour la restriction de régions.
3. **Maîtriser les coûts** : budget et alertes créés avant tout déploiement ([docs/costs.md](../docs/costs.md)).

## 🏗️ Resource Groups

| Resource Group | Rôle | Ressources principales |
| :--- | :--- | :--- |
| `rg-zt-hub` | Connectivité centrale, administration, inspection réseau | `vnet-hub` (`10.0.0.0/16`), `vm-hub-jumpbox`, `fw-zt-hub` *(éphémère)* |
| `rg-zt-spoke-prod` | Charges applicatives et coffre à secrets | `vnet-spoke-prod` (`10.1.0.0/16`), `vm-app-prod`, `kv-zt-secops-kg1`, `pe-kv-zt-secops`, `nat-gw-spoke-prod`, zone `zerotrust.internal` |
| `rg-zt-secops` | Supervision et posture | `law-zt-secops-kg1` (Log Analytics), Microsoft Sentinel, Azure Arc |
| `rg-zt-intune` | Test Endpoint Management | `vm-win11-zt` (Windows 11 Enterprise enrôlé Intune) |

## 🛡️ Politiques Azure appliquées

| Attribution | Type | Effet recherché |
| :--- | :---: | :--- |
| `ASC Default` | Initiative | Audit continu de la conformité (base du Defender for Cloud CSPM) |
| `Azure Key Vault should disable public network access` | Policy | Empêche la création de coffres exposés sur Internet (cohérent avec le module 04) |

## 📸 Preuves

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `screenshots/01-azure-budget-alert.png` | Budget et alertes de coût actifs |
| `screenshots/02-resource-groups-overview.png` | Découpage en 4 Resource Groups |
| `screenshots/03-azure-policy-assignment.png` | Policies attribuées sur l'abonnement |

## 📦 Exports

| Fichier | Contenu |
| :--- | :--- |
| `exports/AssignmentListExport.csv` | Liste des attributions Azure Policy (2 entrées) |

## ⚠️ Points d'attention

- L'export ne contient **pas** la politique de restriction de régions décrite dans l'ADR-0001 : ré-exporter après vérification, ou préciser qu'elle est héritée de l'offre *Azure for Students*.
- `vm-win11-zt` est déployée en **France Central** (le reste en Spain Central) : voir [ADR-0001](../docs/adr/0001-regions-et-politique.md).
- Le nom de l'initiative `ASC Default` contient l'identifiant d'abonnement : à pseudonymiser avant publication ([repo-hygiene](../docs/repo-hygiene.md)).

## ➡️ Suite

Identités et accès : [`01-identity-entra`](../01-identity-entra/).
