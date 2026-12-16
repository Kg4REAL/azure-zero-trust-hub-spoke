# Résultats Defender for Cloud

Source : exports du **13/12/2026** (`05-secops-monitoring/exports/`), référentiel *Microsoft cloud security benchmark*.

## Synthèse

| Indicateur | Valeur |
| :--- | :---: |
| Recommandations ouvertes | **23** |
| ↳ High / Medium / Low | 9 / 8 / 6 |
| Évaluations MCSB | 98 — **22** réussies · **42** en échec · **34** non applicables |

Les plans Defender payants ne sont pas activés afin de limiter les coûts du lab. Les recommandations ci-dessous restent donc à examiner ou à accepter explicitement.

## Backlog de remédiation

| Sév. | Constat | Cause probable | Action proposée | Coût |
| :---: | :--- | :--- | :--- | :---: |
| High | Chiffrement Azure Disk / EncryptionAtHost (Linux ×2, Windows ×1) | Option non activée sur les VMs | Activer *Encryption at host* | Faible |
| High | Mises à jour système périodiques (×2) | Update Manager non configuré | Activer l'évaluation périodique | Faible |
| High | Defender CSPM pour Key Vault, Resource Manager et Storage | Plans payants désactivés | Activer brièvement lors des démonstrations | Variable |
| Medium | Encryption at host (×3) | Paramètre de chiffrement non activé | Activer *Encryption at host* | Faible |
| Medium | Guest Configuration (×3) | Extension absente | Installer l'extension | Faible |
| Medium | Key Vault : protection contre la suppression | *Purge protection* désactivée | L'activer (irréversible) | Nul |
| Medium | Notification e-mail pour les alertes High | Contact de sécurité absent | Renseigner l'adresse de contact | Nul |
| Low | Azure Backup des VMs (×3) | Non configuré pour ce lab éphémère | Accepter le risque ou configurer une sauvegarde | Variable |
| Low | Journaux de diagnostic Key Vault | Non envoyés à Log Analytics | Les activer pour les exploiter dans Sentinel | Faible |

## Suivi à compléter

Pour chaque recommandation, noter si elle est **remédiée**, **acceptée** ou **planifiée**, avec la date de décision.

<!-- TODO : ajouter la capture du Secure Score après remédiation (avant/après) -->
