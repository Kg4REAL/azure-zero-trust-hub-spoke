# 04 — Key Vault (RBAC), Managed Identity & Private Endpoint (`04-data-private-endpoints`)

> **Pilier Zero Trust : Données & Secrets** · *Eliminate static credentials* · *Private network isolation*

## 🎯 Objectifs

1. **Key Vault en mode RBAC** (`kv-zt-secops-kg1`) plutôt qu'en *Access Policies*.
2. **Aucun secret sur le serveur** : `vm-app-prod` s'authentifie via son **identité managée** (IMDS `169.254.169.254`) avec le rôle minimal **Key Vault Secrets User**.
3. **Coffre invisible d'Internet** : accès public désactivé, accès uniquement par **Private Endpoint** `pe-kv-zt-secops` (`10.1.3.4`, `snet-db`) résolu par `privatelink.vaultcore.azure.net`.

Décision détaillée : [ADR-0003](../docs/adr/0003-key-vault-rbac-managed-identity.md).

## 🔑 Attributions RBAC (lues dans l'export)

| Bénéficiaire | Type | Rôle | Portée |
| :--- | :---: | :--- | :--- |
| `vm-app-prod` | Identité managée | `Key Vault Secrets User` | Key Vault |
| `grp-admin` | Groupe | `Key Vault Secrets Officer` | Key Vault |
| Compte administrateur | Utilisateur | `Key Vault Secrets Officer` | Key Vault |
| Compte administrateur | Utilisateur | `Owner` | Abonnement |
| `GitHub-Actions-OIDC-ZT` | Service principal | `Reader` | Abonnement *(préparation du module 07)* |

## 🔄 Flux de récupération d'un secret

```text
vm-app-prod ──(1) jeton via IMDS──► Entra ID
vm-app-prod ──(2) nslookup kv-zt-secops-kg1.vault.azure.net──► 10.1.3.4 (DNS privé)
vm-app-prod ──(3) GET secret + jeton──► Private Endpoint ──► Key Vault (RBAC : Secrets User)
```

## 🔬 Validation

- `nslookup` renvoie l'IP **privée** `10.1.3.4`.
- Le script Python récupère le secret **sans identifiant statique**.
- Depuis Internet, la requête est rejetée (scénario 4 du module [06](../06-attack-and-harden/)).

## 📸 Preuves

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `01-keyvault-rbac-secret.png` | Coffre en mode RBAC, secret créé |
| `02-vm-managed-identity-rbac.png` | Identité managée + rôle `Secrets User` |
| `03-keyvault-private-endpoint.png` | Accès public coupé, Private Endpoint actif |
| `04-imds-secret-retrieval-cli.png` | `nslookup` privé + récupération du secret |

## 📦 Exports

| Fichier | Contenu |
| :--- | :--- |
| `exports/role-assignments-2026-12-13.csv` | 5 attributions RBAC *(contient des identifiants : pseudonymiser)* |
| `exports/get_secret.py` | ❗ **Référencé mais absent de l'archive** — à ajouter (sans secret en dur) |

## ⚠️ Points d'attention

- Defender signale : **journaux de diagnostic Key Vault** non activés et **protection contre la suppression (purge protection)** absente → [security-posture](../docs/security-posture.md).
- Le rôle `Owner` d'abonnement est **permanent** (RBAC Azure), contrairement aux rôles Entra sous PIM.

## ➡️ Suite

Supervision : [`05-secops-monitoring`](../05-secops-monitoring/).
