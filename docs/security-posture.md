# Posture de sécurité — Defender for Cloud

Source : exports du **13/12/2026** (`05-secops-monitoring/exports/`), référentiel *Microsoft cloud security benchmark*.

## Synthèse

| Indicateur | Valeur |
| :--- | :---: |
| Recommandations ouvertes | **23** |
| ↳ High / Medium / Low | 9 / 8 / 6 |
| Évaluations MCSB | 98 — **22** réussies · **42** en échec · **34** non applicables |

> Lecture honnête : le lab privilégie le **coût maîtrisé** (Foundational CSPM, plans payants éteints). Les écarts sont **connus, classés et planifiés**, pas ignorés.

## Backlog de remédiation

| Sév. | Constat | Cause probable | Action proposée | Coût |
| :---: | :--- | :--- | :--- | :---: |
| 🔴 | Chiffrement Azure Disk / EncryptionAtHost (Linux ×2, Windows ×1) | Option non activée sur les VMs | Activer *Encryption at host* | Faible |
| 🔴 | Mises à jour système périodiques (×2) | Update Manager non configuré | Activer l'évaluation périodique | Faible |
| 🔴 | Defender CSPM / for Key Vault / Resource Manager / Storage | Plans payants désactivés | Activer brièvement lors de démos | Variable |
| 🟠 | Encryption at host (×3) | Idem chiffrement | Idem | Faible |
| 🟠 | Guest Configuration (×3) | Extension absente | Installer l'extension | Faible |
| 🟠 | Key Vault : protection contre la suppression | *Purge protection* désactivée | Activer (irréversible) | Nul |
| 🟠 | Notification e-mail alertes High | Contact de sécurité absent | Renseigner l'e-mail de sécurité | Nul |
| 🟢 | Azure Backup des VMs (×3) | Non configuré (lab éphémère) | Accepter (risque documenté) | Variable |
| 🟢 | Journaux de diagnostic Key Vault | Non envoyés à Log Analytics | Activer → alimente Sentinel | Faible |

## Décision à renseigner

Pour chaque ligne : **Remédié / Accepté / Planifié** + date. Cette colonne transforme la liste en preuve de gouvernance.

<!-- TODO : ajouter la capture du Secure Score après remédiation (avant/après) -->
