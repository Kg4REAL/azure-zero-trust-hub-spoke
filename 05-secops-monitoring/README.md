# 05 — Sentinel, Defender for Cloud et Azure Arc (`05-secops-monitoring`)

Ce module décrit la collecte des journaux, les requêtes de détection et les résultats de Defender for Cloud.

## Objectifs

1. **SIEM cloud-native** : `SigninLogs`, `AuditLogs`, `AzureActivity` ingérés dans `law-zt-secops-kg1` (Diagnostic Settings).
2. **Detection engineering** : règles KQL sur mesure, planifiées toutes les 5 minutes, mappées **MITRE ATT&CK**.
3. **Posture** : Defender for Cloud (*Foundational CSPM*) — Secure Score et conformité *Microsoft Cloud Security Benchmark*.
4. **Hybride** : serveur VMware on-premise géré via **Azure Arc**.

## Règles de détection (`queries/`)

| Règle | Sévérité | MITRE | Logique |
| :--- | :---: | :--- | :--- |
| **SOC – Utilisation du compte Break-Glass** | High | `T1078` — Valid Accounts | Connexion réussie (`ResultType == 0`) du compte d'urgence |
| **SOC – Échecs de connexion multiples Entra ID** | Medium | `T1110` — Brute Force | ≥ 5 échecs par utilisateur et IP sur fenêtre de 5 min |

Chaque règle est testée dans le module [06](../06-attack-and-harden/) (scénario 5) ; table complète : [mitre-attack-mapping](../docs/mitre-attack-mapping.md).

## Résultats Defender for Cloud (export du 13/12/2026)

| Indicateur | Valeur |
| :--- | :---: |
| Recommandations ouvertes | **23** (9 High · 8 Medium · 6 Low) |
| Évaluations MCSB | **98** (22 réussies · 42 en échec · 34 non applicables) |
| Ressources concernées | VMs (14), abonnement (7), Key Vault (2) |

Analyse et plan de remédiation : [docs/security-posture.md](../docs/security-posture.md).

## Captures disponibles

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `01-sentinel-data-connectors.png` | Diagnostic Settings et connecteurs actifs |
| `02-sentinel-analytics-kql.png` | Règles actives et mapping MITRE |
| `03-sentinel-kql-logs-hunting.jpg` | Investigation de logs en KQL |
| `04-defender-for-cloud-score.png` | Secure Score |
| `05-defender-recommendations.png` | Recommandations CSPM |

## Exports

| Fichier | Contenu |
| :--- | :--- |
| `queries/01-detect-breakglass-login.kql` | Règle break-glass |
| `queries/02-detect-entra-bruteforce.kql` | Fichier de la règle brute force à ajouter |
| `exports/query_data.csv` | Résultat de la requête brute force (2 événements `50053`) |
| `exports/MicrosoftDefenderForCloudRecommendations_….csv` | 23 recommandations |
| `exports/MicrosoftDefenderForCloudRegulatoryCompliance_….csv` | 98 évaluations MCSB |

## Points à vérifier

- ❗ La capture **Azure Arc** (`05-azure-arc-onprem-server.png`) était référencée mais **n'est pas dans l'archive** : l'ajouter ou retirer la mention.
- L'extension du fichier de la capture 03 est `.jpg` (corrigé ci-dessus).
- La requête break-glass contenait un identifiant réel codé en dur : version assainie fournie, voir [repo-hygiene](../docs/repo-hygiene.md).

## Étape suivante

Valider tout cela par l'attaque : [`06-attack-and-harden`](../06-attack-and-harden/).
