# 🛡️ Zero Trust Hub & Spoke sur Azure + Microsoft 365 — du design au SOC

[![Azure](https://img.shields.io/badge/Microsoft-Azure-0078D4?logo=microsoftazure&logoColor=white)](#-stack-technique)
[![Entra ID](https://img.shields.io/badge/Entra%20ID-P2-5E5EBA)](./01-identity-entra/)
[![Sentinel](https://img.shields.io/badge/SIEM-Sentinel%20%2B%20KQL-D13438)](./05-secops-monitoring/)
[![MITRE ATT&CK](https://img.shields.io/badge/MITRE-ATT%26CK-red)](./docs/mitre-attack-mapping.md)
[![Modules](https://img.shields.io/badge/modules-7%2F8-brightgreen)](#-tableau-de-bord)
[![License: MIT](https://img.shields.io/badge/license-MIT-lightgrey)](./LICENSE)

> Un laboratoire complet, documenté et **prouvé** : identités, postes, réseau, données et supervision sécurisés selon les principes **Zero Trust** (*Verify explicitly · Least privilege · Assume breach*), puis **attaqué** pour vérifier que chaque contrôle tient.

---

## 🎯 En bref

| | |
|---|---|
| **Objectif** | Concevoir, déployer, attaquer et superviser une infrastructure Zero Trust de bout en bout (Azure + M365 E5) |
| **Approche** | Chaque contrôle est accompagné d'une **preuve** (capture, export JSON/CSV, requête KQL) et d'un **test offensif** |
| **Périmètre** | 4 Resource Groups, 2 VNets en Hub & Spoke, Entra ID P2, Intune, Purview, Sentinel, Defender for Cloud, Azure Arc |
| **Région** | Spain Central ([ADR-0001](./docs/adr/0001-regions-et-politique.md)) |
| **Budget** | Abonnement *Azure for Students* — services horaires déployés en sessions courtes ([coûts](./docs/costs.md)) |

### Ce que ce dépôt démontre

- **Identité** : PIM (rôles éligibles, élévation JIT), Conditional Access, Identity Protection, compte break-glass surveillé, SSO OIDC/SAML.
- **Postes & données** : Intune MDM/MAM, Windows Autopilot, conformité appareil liée à l'accès conditionnel, DLP Purview (PCI DSS).
- **Réseau** : Hub & Spoke, NSG, Azure Firewall (règles FQDN), routage forcé UDR, NAT Gateway, Private DNS.
- **Secrets** : Key Vault en RBAC, Managed Identity (zéro mot de passe), Private Endpoint avec accès public coupé.
- **Détection** : Sentinel, règles KQL mappées MITRE ATT&CK, Defender for Cloud (CSPM), Azure Arc.
- **Validation** : 5 scénarios Red Team / Blue Team avec résultat observé.

---

## 🏗️ Architecture

![Architecture Zero Trust Hub & Spoke](./azure-hub-spoke-architecture.png)

> ℹ️ Ce schéma représente l'**architecture cible**. Le détail de ce qui est déployé (et de ce qui reste à faire : Bastion, Storage, PostgreSQL, Checkov/Trivy) est dans **[docs/architecture.md](./docs/architecture.md)**.

Vue d'ensemble par plan : **Identité** (Entra ID) → **Appareils & données** (Intune, M365, Purview) → **Réseau** (Hub & Spoke, Firewall) → **Données** (Key Vault + Private Endpoint) → **Détection** (Log Analytics, Sentinel, Defender).

---

## 📊 Tableau de bord

| Module | Ce qui est démontré | Preuves | Statut |
| :--- | :--- | :---: | :---: |
| **[`00-scoping`](./00-scoping/)** | Resource Groups, Azure Policy, budget & alertes FinOps | 3 captures · 1 export | ✅ |
| **[`01-identity-entra`](./01-identity-entra/)** | PIM, break-glass, Named Locations, 5 politiques CA, Identity Protection, SSO OIDC/SAML | 5 captures · 5 JSON | ✅ |
| **[`02-endpoints-m365`](./02-endpoints-m365/)** | Intune MDM/MAM, Autopilot, durcissement USB, M365, DLP PCI DSS | 8 captures · 4 exports | ✅ |
| **[`03-network-hub-spoke`](./03-network-hub-spoke/)** | Hub & Spoke, Firewall FQDN, UDR, NAT Gateway, Private DNS | 6 captures · 4 exports | ✅ |
| **[`04-data-private-endpoints`](./04-data-private-endpoints/)** | Key Vault RBAC, Managed Identity, Private Endpoint (`10.1.3.4`) | 4 captures · 1 export | ✅ |
| **[`05-secops-monitoring`](./05-secops-monitoring/)** | Sentinel, 2 règles KQL (T1078, T1110), Defender for Cloud, Arc | 5 captures · 3 exports · 2 KQL | ✅ |
| **[`06-attack-and-harden`](./06-attack-and-harden/)** | 5 scénarios offensifs et résultats observés | 4 captures · 1 export | ✅ |
| **[`07-iac-cicd`](./07-iac-cicd/)** | Terraform + GitHub Actions (OIDC sans secret) | — | 🚧 |

---

## 🧭 Zero Trust en un coup d'œil

| Principe | Comment il est appliqué ici | Module |
| :--- | :--- | :---: |
| **Verify explicitly** | MFA, risque de connexion, localisation, appareil conforme évalués à chaque accès | 01 · 02 |
| **Least privilege** | PIM (aucun admin permanent), RBAC minimal (`Key Vault Secrets User`), NSG en refus par défaut | 01 · 03 · 04 |
| **Assume breach** | Segmentation, sortie filtrée par le Firewall, secrets sans mot de passe, détection Sentinel, tests d'attaque | 03 · 04 · 05 · 06 |

Correspondance détaillée avec les piliers Microsoft : [docs/zero-trust-mapping.md](./docs/zero-trust-mapping.md).

---

## ⚔️ Attaque & Défense (résumé)

| # | Attaque simulée | Contrôle qui l'arrête | Résultat |
| :-: | :--- | :--- | :--- |
| 1 | Connexion depuis un poste non conforme | Conditional Access + conformité Intune | ⛔ Bloqué |
| 2 | Scan / mouvement latéral vers `10.1.3.4` | NSG `nsg-snet-db` | ⛔ Paquets rejetés |
| 3 | Sortie Internet / exfiltration depuis la VM | UDR + Azure Firewall | ⛔ `HTTP 470 — Deny` |
| 4 | Accès au Key Vault depuis Internet | Public access désactivé + Private Endpoint | ⛔ Rejeté |
| 5 | Brute force sur un compte Entra (T1110) | Smart Lockout + règle Sentinel | 🔒 `50053` + alerte |

Détail et preuves : [`06-attack-and-harden`](./06-attack-and-harden/) · techniques ATT&CK : [docs/mitre-attack-mapping.md](./docs/mitre-attack-mapping.md).

---

## 📈 Posture de sécurité mesurée

Exports Defender for Cloud du 13/12/2026 (*Microsoft cloud security benchmark*) :

- **23** recommandations ouvertes : **9** High · **8** Medium · **6** Low.
- **98** évaluations de conformité : **22** réussies · **42** en échec · **34** non applicables.
- Les écarts sont **assumés et documentés** (plans Defender payants non activés pour rester dans le budget) → [docs/security-posture.md](./docs/security-posture.md).

---

## 🗂️ Structure du dépôt

```text
azure-zero-trust-hub-spoke/
├── README.md                    ← vous êtes ici
├── azure-hub-spoke-architecture.png
├── 00-scoping/                  # gouvernance, Resource Groups, Policy, FinOps
├── 01-identity-entra/           # PIM, Conditional Access, Identity Protection, SSO
├── 02-endpoints-m365/           # Intune, Autopilot, M365, Purview DLP
├── 03-network-hub-spoke/        # VNets, Firewall, UDR, NAT, Private DNS
├── 04-data-private-endpoints/   # Key Vault, Managed Identity, Private Endpoint
├── 05-secops-monitoring/        # Sentinel, KQL, Defender for Cloud, Arc
├── 06-attack-and-harden/        # scénarios Red/Blue Team
├── 07-iac-cicd/                 # Terraform + GitHub Actions (à venir)
├── docs/
│   ├── architecture.md          # réalisé vs cible, flux, IPAM
│   ├── zero-trust-mapping.md    # piliers Zero Trust ↔ contrôles
│   ├── mitre-attack-mapping.md  # techniques ATT&CK ↔ détections
│   ├── threat-model.md          # STRIDE
│   ├── security-posture.md      # résultats Defender + backlog
│   ├── runbook.md               # reproduire / démonter le lab
│   ├── costs.md                 # FinOps
│   ├── lessons-learned.md       # retours d'expérience
│   ├── roadmap.md               # limites connues & suite
│   ├── repo-hygiene.md          # pseudonymisation avant publication
│   └── adr/                     # décisions d'architecture (ADR)
└── scripts/                     # export Azure, pseudonymisation, contrôle du dépôt
```

Chaque module suit le même format : **Objectifs → Déploiement → Validation → Preuves → Exports → Limites**.

---

## 🧰 Stack technique

`Microsoft Azure` · `Entra ID P2` · `Intune (MDM/MAM)` · `Windows Autopilot` · `Microsoft 365 E5` · `Purview DLP` · `Azure Firewall` · `NAT Gateway` · `Private DNS` · `Key Vault` · `Managed Identity` · `Microsoft Sentinel (KQL)` · `Defender for Cloud` · `Azure Arc` · `Python` · `PowerShell` · `Bash` · `Terraform` *(à venir)* · `GitHub Actions OIDC` *(à venir)*

---

## 🔁 Reproduire le lab

Prérequis, ordre de déploiement et commandes de nettoyage : **[docs/runbook.md](./docs/runbook.md)**.
⚠️ Azure Firewall, NAT Gateway et Private Endpoints sont facturés à l'heure : déployez par sessions courtes ([docs/costs.md](./docs/costs.md)).

## 🔒 Données et confidentialité

Les exports et captures proviennent d'un tenant de laboratoire. Les scripts [`sanitize.py`](./scripts/sanitize.py) et [`check-repo.sh`](./scripts/check-repo.sh) pseudonymisent les identifiants et vérifient l'absence de secrets avant publication — voir [docs/repo-hygiene.md](./docs/repo-hygiene.md).

## 🗺️ Suite

Industrialisation Terraform + pipeline GitHub Actions, durcissement des écarts Defender, ajout de Bastion — voir [docs/roadmap.md](./docs/roadmap.md).

## 👤 Auteur & licence

**Ibrahima Dia** — Cybersécurité · Purple Team · Cloud security
<!-- TODO : lien LinkedIn / GitHub / portfolio -->

Distribué sous licence [MIT](./LICENSE).
