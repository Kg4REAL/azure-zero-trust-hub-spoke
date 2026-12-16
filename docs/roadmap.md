# Limites connues & feuille de route

Documenter ses limites est un signal de maturité : voici ce qui reste, classé par priorité.

## 🔧 À corriger (cohérence du dépôt)

| # | Sujet | Action |
| :-: | :--- | :--- |
| 1 | `CA03 – Bloquer pays interdits` est **désactivée** dans l'export | La réactiver ou expliquer pourquoi |
| 2 | Politique « appareil conforme » non numérotée | Renommer en `CA05` |
| 3 | *Legacy auth* et *Access Reviews* cités mais sans preuve | Ajouter `CA06` + capture, ou retirer |
| 4 | `get_secret.py` et la capture Azure Arc absents | Les ajouter |
| 5 | Scénario 2 (NSG) sans capture | Ajouter la preuve du refus |
| 6 | ADR-0001 dit « tout en Spain Central » mais `vm-win11-zt` est en France Central | Documenter l'exception |
| 7 | La politique de restriction de régions n'est pas dans l'export Policy | Ré-exporter |
| 8 | Schéma = cible (Bastion, Storage, PostgreSQL) | Distinguer *déployé* / *prévu* |

## 🛡️ Durcissement technique

- Mettre l'accès jumpbox sous **NSG restreint** à l'IP de confiance, ou déployer **Bastion**.
- **Azure RBAC sous PIM** pour `Owner` (Entra ID P2 le permet).
- Activer **purge protection** et **diagnostic logs** du Key Vault → alimenter Sentinel.
- Activer les **logs de flux NSG** et les **journaux Firewall** → nouvelles règles KQL (T1021, T1041).
- Chiffrement *Encryption at host*, évaluation des mises à jour, Guest Configuration ([security-posture](./security-posture.md)).
- Terraform : rôle de moindre privilège pour `apply`, *backend* distant verrouillé.

## 🚀 Évolutions

| Priorité | Évolution | Valeur |
| :-: | :--- | :--- |
| ⭐⭐⭐ | Terraform + GitHub Actions OIDC + Checkov/Trivy | Reproductibilité, DevSecOps |
| ⭐⭐⭐ | Règles KQL supplémentaires + playbook Logic App (réponse automatique) | Detection engineering / SOAR |
| ⭐⭐ | Storage + PostgreSQL derrière Private Endpoints | Aligner réalisé et cible |
| ⭐⭐ | Azure Bastion | Zéro IP publique d'administration |
| ⭐ | Étiquettes de sensibilité Purview, BitLocker via Intune | Protection des données |
| ⭐ | Version anglaise du README | Visibilité internationale |
