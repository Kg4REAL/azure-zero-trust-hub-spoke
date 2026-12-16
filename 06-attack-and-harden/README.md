# 06 — Tests des contrôles et détections (`06-attack-and-harden`)

Ce module rassemble les essais réalisés pour vérifier le comportement des contrôles et des alertes. Les résultats et les preuves disponibles sont indiqués ci-dessous.

## Scénarios

| # | Attaque / test | Cible | Contrôle testé | Résultat observé | Preuve |
| :-: | :--- | :--- | :--- | :--- | :---: |
| 1 | Connexion depuis un poste **non conforme** | Portail M365 (`user.test`) | Conditional Access + conformité Intune | Accès bloqué tant que Windows 11 n'est pas conforme | `01-…device-block.png` |
| 2 | Mouvement latéral / scan | `10.1.3.4` depuis `vm-app-prod` | NSG `nsg-snet-db` | ICMP/HTTP rejetés (`Deny-All-Inbound-ZT`) | Capture à ajouter |
| 3 | Sortie Internet non autorisée | `http://example.com` depuis `vm-app-prod` | UDR + Azure Firewall | `HTTP/1.1 470 — Action: Deny. Reason: No rule matched` | `02-…egress-deny-test.png` |
| 4 | Accès externe au coffre | `kv-zt-secops-kg1.vault.azure.net` depuis Internet | Accès public désactivé + Private Endpoint | Requête rejetée ; lecture possible uniquement en privé | `03-…public-access-denied.png` |
| 5 | Tentatives répétées (T1110) | Compte Entra `user.test` | Smart Lockout + règle Sentinel | `ResultType 50053` et corrélation dans `SigninLogs` | `04-…bruteforce-detection.jpg` |

## Détection du scénario 5

```text
Tentatives répétées ─► Entra ID Smart Lockout (50053) ─► SigninLogs ─► Règle KQL (≥5 échecs / 5 min) ─► Incident Sentinel
```

La règle KQL correspondante est décrite dans le [module de supervision](../05-secops-monitoring/README.md) ; son fichier reste à ajouter.

## Captures à intégrer

| Fichier | Scénario |
| :--- | :-: |
| `screenshots/01-conditional-access-device-block.png` | 1 |
| `screenshots/02-firewall-egress-deny-test.png` | 3 |
| `screenshots/03-keyvault-public-access-denied.png` | 4 |
| `screenshots/04-sentinel-bruteforce-detection.jpg` | 5 |

## Exports

| Fichier | Contenu |
| :--- | :--- |
| `exports/bruteforce-signin-logs.csv` | 2 événements `50053` *(contient un UPN et des IP : pseudonymiser)* |

## Informations à consigner pour chaque scénario

*Hypothèse → Commande/action → Résultat observé → Contrôle responsable → Détection associée → Amélioration.* Le scénario 2 gagnerait à suivre ce format avec une capture du refus NSG et un log de flux.

## Étape suivante

Industrialisation : [`07-iac-cicd`](../07-iac-cicd/).
