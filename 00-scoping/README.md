# 00 — Cadrage, gouvernance et FinOps (`00-scoping`)

Ce module pose le cadre du lab : organisation des ressources, règles Azure et suivi du budget.

## Objectifs

1. **Segmenter** les ressources par fonction (Hub, Spoke Production, SecOps, Endpoints) via des *Resource Groups* dédiés.
2. **Prévenir** les dérives avec Azure Policy (initiative `ASC Default` + refus de l'accès public aux Key Vault). Les écarts de région sont décrits dans la [feuille de route](../docs/roadmap.md).
3. **Maîtriser les coûts** : budget et alertes créés avant tout déploiement ([docs/costs.md](../docs/costs.md)).

## Groupes de ressources

| Resource Group | Rôle | Ressources principales |
| :--- | :--- | :--- |
| `rg-zt-hub` | Connectivité centrale, administration, inspection réseau | `vnet-hub` (`10.0.0.0/16`), `vm-hub-jumpbox`, `fw-zt-hub` *(éphémère)* |
| `rg-zt-spoke-prod` | Charges applicatives et coffre à secrets | `vnet-spoke-prod` (`10.1.0.0/16`), `vm-app-prod`, `kv-zt-secops-kg1`, `pe-kv-zt-secops`, `nat-gw-spoke-prod`, zone `zerotrust.internal` |
| `rg-zt-secops` | Supervision et posture | `law-zt-secops-kg1` (Log Analytics), Microsoft Sentinel, Azure Arc |
| `rg-zt-intune` | Test Endpoint Management | `vm-win11-zt` (Windows 11 Enterprise enrôlé Intune) |

## Politiques Azure appliquées

| Attribution | Type | Effet recherché |
| :--- | :---: | :--- |
| `ASC Default` | Initiative | Audit continu de la conformité (base du Defender for Cloud CSPM) |
| `Azure Key Vault should disable public network access` | Policy | Empêche la création de coffres exposés sur Internet (cohérent avec le module 04) |

## Captures disponibles

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `screenshots/01-azure-budget-alert.png` | Budget et alertes de coût actifs |
| `screenshots/02-resource-groups-overview.png` | Découpage en 4 Resource Groups |
| `screenshots/03-azure-policy-assignment.png` | Policies attribuées sur l'abonnement |

## Exports

| Fichier | Contenu |
| :--- | :--- |
| `exports/AssignmentListExport.csv` | Liste des attributions Azure Policy (2 entrées) |

## Points à vérifier

- L'export ne contient **pas** la politique de restriction de régions : vérifier si elle est héritée de l'offre *Azure for Students* ou s'il faut la réexporter.
- `vm-win11-zt` est déployée en **France Central** (le reste en Spain Central) ; cette exception est signalée dans la documentation sur l'[architecture](../docs/architecture.md).
- Les identifiants d'abonnement des exports ont été pseudonymisés ; relire les fichiers avant toute nouvelle publication ([repo-hygiene](../docs/repo-hygiene.md)).

## Étape suivante

Identités et accès : [`01-identity-entra`](../01-identity-entra/).
