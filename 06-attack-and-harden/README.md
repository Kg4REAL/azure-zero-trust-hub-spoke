# 06 — Attack & Harden : valider chaque contrôle (`06-attack-and-harden`)

> **« Un contrôle non testé n'est qu'une hypothèse. »** Ce module attaque l'infrastructure pour prouver que le Zero Trust tient — et que la détection voit.

## ⚔️ Matrice des scénarios

| # | Attaque / test | Cible | Contrôle testé | Résultat observé | Preuve |
| :-: | :--- | :--- | :--- | :--- | :---: |
| 1 | Connexion depuis un poste **non conforme** | Portail M365 (`user.test`) | Conditional Access + conformité Intune | ⛔ Accès bloqué tant que Windows 11 n'est pas conforme | `01-…device-block.png` |
| 2 | **Mouvement latéral / scan** | `10.1.3.4` depuis `vm-app-prod` | NSG `nsg-snet-db` | ⛔ ICMP/HTTP rejetés (`Deny-All-Inbound-ZT`) | ❗ à ajouter |
| 3 | **Exfiltration / C2 sortant** | `http://example.com` depuis `vm-app-prod` | UDR + Azure Firewall | ⛔ `HTTP/1.1 470 — Action: Deny. Reason: No rule matched` | `02-…egress-deny-test.png` |
| 4 | **Accès externe au coffre** | `kv-zt-secops-kg1.vault.azure.net` depuis Internet | Public access désactivé + Private Endpoint | ⛔ Requête rejetée ; lecture OK uniquement en privé | `03-…public-access-denied.png` |
| 5 | **Brute force** (T1110) | Compte Entra `user.test` | Smart Lockout + règle Sentinel | 🔒 `ResultType 50053` + corrélation dans `SigninLogs` | `04-…bruteforce-detection.jpg` |

## 🔁 Chaîne détection → réaction (scénario 5)

```text
Tentatives répétées ─► Entra ID Smart Lockout (50053) ─► SigninLogs ─► Règle KQL (≥5 échecs / 5 min) ─► Incident Sentinel
```

La requête utilisée se trouve dans [`05-secops-monitoring/queries`](../05-secops-monitoring/queries/02-detect-entra-bruteforce.kql).

## 📸 Preuves

| Fichier | Scénario |
| :--- | :-: |
| `screenshots/01-conditional-access-device-block.png` | 1 |
| `screenshots/02-firewall-egress-deny-test.png` | 3 |
| `screenshots/03-keyvault-public-access-denied.png` | 4 |
| `screenshots/04-sentinel-bruteforce-detection.jpg` | 5 |

## 📦 Exports

| Fichier | Contenu |
| :--- | :--- |
| `exports/bruteforce-signin-logs.csv` | 2 événements `50053` *(contient un UPN et des IP : pseudonymiser)* |

## 🧪 Format recommandé pour chaque scénario

*Hypothèse → Commande/action → Résultat observé → Contrôle responsable → Détection associée → Amélioration.* Le scénario 2 gagnerait à suivre ce format avec une capture du refus NSG et un log de flux.

## ➡️ Suite

Industrialisation : [`07-iac-cicd`](../07-iac-cicd/).
