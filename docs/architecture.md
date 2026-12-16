# Architecture — réalisé vs cible

Deux schémas existent : [`azure-hub-spoke-architecture.png`](../azure-hub-spoke-architecture.png) (infrastructure cible) et [`diagrams/architecture-v2.png`](./diagrams/architecture-v2.png) (vue par plans Zero Trust). Ce document dit **ce qui est réellement déployé**.

## Principes de conception

1. **Aucune IP publique sur le serveur applicatif** — `vm-app-prod` n'en a pas ; seuls le jumpbox (point d'entrée) et le poste de test Windows en ont une.
2. **Identités managées partout** — pas de mot de passe ni de clé sur les VMs.
3. **Trafic privé de bout en bout** — Private Endpoint + Private DNS, accès public coupé.
4. **Sortie contrôlée** — UDR `0.0.0.0/0` vers le Firewall, autorisation par FQDN.
5. **Tout est observable** — journaux vers Log Analytics, détections dans Sentinel.

## Plans de l'architecture

| Plan | Composants déployés | Module |
| :--- | :--- | :---: |
| Identité | Entra ID P2, PIM, Conditional Access, Identity Protection, SSO | 01 |
| Appareils & données | Intune (MDM/MAM), Autopilot, M365, Purview DLP | 02 |
| Réseau | Hub & Spoke, peering, NSG, Azure Firewall, UDR, NAT Gateway, Private DNS | 03 |
| Données | Key Vault (RBAC), Managed Identity, Private Endpoint | 04 |
| Détection | Log Analytics, Sentinel, Defender for Cloud, Azure Arc | 05 |
| Gouvernance | Resource Groups, Azure Policy, budget | 00 |

## Plan d'adressage

| Réseau | CIDR | Sous-réseaux |
| :--- | :--- | :--- |
| `vnet-hub` | `10.0.0.0/16` | `snet-mgmt` `10.0.0.0/24` · `AzureFirewallSubnet` `10.0.3.0/26` |
| `vnet-spoke-prod` | `10.1.0.0/16` | `snet-app` `10.1.2.0/24` · `snet-db` `10.1.3.0/24` |

## Réalisé vs cible

| Élément | Schéma cible | État réel | Écart à documenter |
| :--- | :--- | :--- | :--- |
| Accès administrateur | Azure Bastion (sans IP publique) | **Jumpbox** `vm-hub-jumpbox` **avec IP publique** | Documenter la restriction NSG ; Bastion = évolution (coût horaire) |
| Région | Spain Central partout | `vm-win11-zt` en **France Central** | Exception à justifier dans l'ADR-0001 |
| Azure Firewall | ✅ | ✅ déployé puis supprimé (session courte) | Preuves = captures/exports |
| Key Vault + Private Endpoint | ✅ | ✅ | — |
| Storage (Blob) + Private Endpoint | ✅ | ❌ non déployé | Périmètre futur |
| PostgreSQL + Private Endpoint | ✅ | ❌ non déployé | Périmètre futur |
| Sous-réseau dédié aux PE | `snet-private-endpoints` | `snet-db` utilisé pour le PE | Renommer ou aligner le schéma |
| NSG / ASG | ✅ | NSG par sous-réseau | ASG non utilisés |
| Terraform + Checkov/Trivy | ✅ | 🚧 App OIDC prête, code à écrire | Module 07 |
| Sentinel | « optionnel » | ✅ déployé | Mettre le schéma à jour |

> 💡 Conseil : ajouter une légende « *déployé / prévu* » sur le schéma (traits pleins vs pointillés) pour que le visuel reste honnête.

## Flux principaux

| Flux | Chemin | Contrôles |
| :--- | :--- | :--- |
| Administration | Poste admin → jumpbox (hub) → `vm-app-prod` | CA admin, NSG, aucune IP publique sur l'app |
| Sortie Internet | `snet-app` → UDR → Firewall → Internet | Règles FQDN, refus par défaut |
| Secrets | `vm-app-prod` → IMDS → Entra ID, puis → PE `10.1.3.4` → Key Vault | RBAC `Secrets User`, DNS privé |
| Télémétrie | Entra / Azure / M365 → Log Analytics → Sentinel | Diagnostic Settings, règles KQL |

## Points de conception à expliciter

- **NAT Gateway vs UDR** : une route par défaut vers un Firewall l'emporte pour le trafic sortant ; indiquer quel sous-réseau utilise la NAT Gateway.
- **Peering** : par défaut le trafic circule librement entre réseaux appairés → les NSG sont la vraie frontière (voir [lessons-learned](./lessons-learned.md)).
- **Région unique** ([ADR-0001](./adr/0001-regions-et-politique.md)) : pas de redondance géographique, hors périmètre du lab.
