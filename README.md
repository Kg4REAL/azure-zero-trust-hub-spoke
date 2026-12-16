# Zero Trust sur Azure et Microsoft 365

Je construis ce dépôt autour d'un laboratoire Azure et Microsoft 365. J'y décris les choix d'architecture, les réglages que j'ai testés et les points qu'il me reste à terminer.

Le projet est encore en cours. Les captures et exports disponibles sont rangés dans leurs modules ; certains éléments restent à compléter, et le module Terraform/GitHub Actions reste à réaliser. Les écarts connus sont notés dans les modules et dans la [feuille de route](./docs/roadmap.md).

## Périmètre du laboratoire

Le lab couvre quatre groupes de ressources, deux réseaux virtuels en Hub & Spoke, ainsi que des services Entra ID P2, Intune, Purview, Sentinel, Defender for Cloud et Azure Arc. Il utilise un abonnement Azure for Students ; certains services ont donc été déployés uniquement pendant les tests pour limiter les coûts.

Les modules suivent les étapes du projet :

| Module | Sujet | État dans le dépôt |
| :--- | :--- | :--- |
| [`00-scoping`](./00-scoping/) | Gouvernance, Azure Policy et budget | README, captures et exports disponibles |
| [`01-identity-entra`](./01-identity-entra/) | Identités, PIM et accès conditionnel | README, captures et exports disponibles |
| [`02-endpoints-m365`](./02-endpoints-m365/) | Intune, Autopilot et protection des données | README, captures et exports disponibles |
| [`03-network-hub-spoke`](./03-network-hub-spoke/) | Réseau, pare-feu, routage et DNS privé | README, captures et exports disponibles |
| [`04-data-private-endpoints`](./04-data-private-endpoints/) | Key Vault et Private Endpoint | README, captures et exports disponibles ; script à ajouter |
| [`05-secops-monitoring`](./05-secops-monitoring/) | Sentinel, KQL et Defender for Cloud | README, requêtes, captures et exports disponibles |
| [`06-attack-and-harden`](./06-attack-and-harden/) | Tests des contrôles et détection | README, captures et exports disponibles |
| [`07-iac-cicd`](./07-iac-cicd/) | Terraform et GitHub Actions avec OIDC | Conception documentée ; code et pipeline à construire |

## Architecture

![Schéma cible du laboratoire Zero Trust Hub & Spoke](./azure-hub-spoke-architecture.png)

Le schéma représente l'architecture visée, pas uniquement les ressources actuellement déployées. La différence entre le lab et la cible est détaillée dans [docs/architecture.md](./docs/architecture.md).

Le réseau comprend un hub et un spoke, des NSG, un Azure Firewall, des routes UDR, une NAT Gateway et du DNS privé. Côté données, le Key Vault utilise RBAC, une identité managée et un Private Endpoint. Les journaux sont centralisés dans Log Analytics et exploités par Sentinel.

## Principes Zero Trust

| Principe | Exemple dans le lab | Modules |
| :--- | :--- | :--- |
| Vérifier explicitement | MFA, risque de connexion, emplacement et conformité de l'appareil | 01, 02 |
| Limiter les privilèges | PIM, rôle `Key Vault Secrets User` et règles NSG | 01, 03, 04 |
| Partir du principe qu'une compromission est possible | Segmentation, sortie réseau filtrée et alertes Sentinel | 03, 04, 05, 06 |

La [cartographie Zero Trust](./docs/zero-trust-mapping.md) donne le détail des contrôles.

## Tests documentés

Les modules décrivent cinq essais : accès depuis un appareil non conforme, trafic bloqué par un NSG, sortie Internet refusée par le pare-feu, accès externe au Key Vault et tentatives de connexion répétées. Les résultats rapportés et les éléments qui restent à ajouter sont dans [`06-attack-and-harden`](./06-attack-and-harden/).

Les requêtes de détection sont associées aux techniques MITRE ATT&CK dans [docs/mitre-attack-mapping.md](./docs/mitre-attack-mapping.md).

## Posture de sécurité

Les exports Defender for Cloud datés du 13 décembre 2026 comptent 23 recommandations ouvertes (9 High, 8 Medium et 6 Low) et 98 évaluations MCSB (22 réussies, 42 en échec et 34 non applicables). Les plans Defender payants n'ont pas été activés pour maîtriser le coût du lab. Le détail et les actions envisagées sont dans [docs/security-posture.md](./docs/security-posture.md).

## Structure

```text
azure-zero-trust-hub-spoke/
├── 00-scoping/                  # gouvernance, Azure Policy et budget
├── 01-identity-entra/           # PIM, accès conditionnel et SSO
├── 02-endpoints-m365/           # Intune, Autopilot et Purview
├── 03-network-hub-spoke/        # VNets, pare-feu, UDR et DNS privé
├── 04-data-private-endpoints/   # Key Vault et Private Endpoint
├── 05-secops-monitoring/        # Sentinel, KQL et Defender for Cloud
├── 06-attack-and-harden/        # essais et résultats
├── 07-iac-cicd/                 # Terraform et GitHub Actions (à venir)
├── docs/                        # architecture, coûts, risques et décisions
└── scripts/                     # export, pseudonymisation et contrôle
```

Le dépôt contient aussi le schéma d'architecture et les documents de décision (ADR).

## Outils et services

Azure, Entra ID P2, Intune, Microsoft 365 E5, Purview, Azure Firewall, NAT Gateway, Private DNS, Key Vault, Managed Identity, Sentinel, Defender for Cloud, Azure Arc, Python, PowerShell et Bash. Terraform et GitHub Actions OIDC sont prévus dans le module 07.

## Reproduire et nettoyer le lab

Les prérequis, l'ordre de déploiement et les commandes de nettoyage sont dans le [runbook](./docs/runbook.md). Azure Firewall, NAT Gateway et Private Endpoints peuvent coûter tant qu'ils sont déployés ; consulte aussi le document sur les [coûts](./docs/costs.md).

## Données et confidentialité

Les exports et captures sont des exemples pseudonymisés, mais doivent toujours être relus avant publication. [`sanitize.py`](./scripts/sanitize.py) traite les fichiers texte placés dans `exports-raw/` ; il ne nettoie pas les captures ni les archives déjà présentes dans `exports/`. Consulte [docs/repo-hygiene.md](./docs/repo-hygiene.md) et lance [`check-repo.sh`](./scripts/check-repo.sh) avant chaque publication.

## À propos

Ibrahima Dia — cybersécurité, Purple Team et sécurité cloud.

Distribué sous licence [MIT](./LICENSE).
