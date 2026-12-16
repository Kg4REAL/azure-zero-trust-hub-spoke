# ADR-0003 : Key Vault en RBAC, identité managée et Private Endpoint

- **Date** : décembre 2026
- **Statut** : accepté

## Contexte
L'application doit lire des secrets sans qu'aucun mot de passe ou clé ne soit stocké sur la VM, et sans exposer le coffre sur Internet.

## Options envisagées
1. Key Vault avec *Access Policies* + secret d'application stocké sur la VM.
2. Key Vault en **RBAC** + **identité managée** + accès public activé avec pare-feu IP.
3. Key Vault en **RBAC** + identité managée + **Private Endpoint** + accès public désactivé.

## Décision
Option **3** : rôle minimal `Key Vault Secrets User` pour l'identité de `vm-app-prod`, accès réseau uniquement via `pe-kv-zt-secops` (`10.1.3.4`), résolution par `privatelink.vaultcore.azure.net`, renforcé par l'Azure Policy refusant l'accès public.

## Conséquences
- ✅ Aucune donnée d'identification statique, surface réseau minimale, traçabilité RBAC.
- ⚠️ Coût horaire du Private Endpoint ; dépendance au DNS privé (une zone mal liée casse la résolution).
- ⚠️ À compléter : *purge protection* et journaux de diagnostic.
