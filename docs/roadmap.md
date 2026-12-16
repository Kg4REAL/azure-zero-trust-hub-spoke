# Limites et prochaines étapes

Voici les écarts relevés dans le dépôt et les améliorations envisagées.

## À corriger dans la documentation

| # | Sujet | Prochaine action |
| :-: | :--- | :--- |
| 1 | `CA03 – Bloquer pays interdits` est **désactivée** dans l'export | La réactiver ou expliquer pourquoi |
| 2 | Politique « appareil conforme » non numérotée | Renommer en `CA05` |
| 3 | *Legacy auth* et *Access Reviews* cités mais sans preuve | Ajouter `CA06` + capture, ou retirer |
| 4 | `get_secret.py` et la capture Azure Arc absents | Les ajouter |
| 5 | Scénario 2 (NSG) sans capture | Ajouter la preuve du refus |
| 6 | ADR-0001 dit « tout en Spain Central » mais `vm-win11-zt` est en France Central | Documenter l'exception |
| 7 | La politique de restriction de régions n'est pas dans l'export Policy | Ré-exporter |
| 8 | Schéma = cible (Bastion, Storage, PostgreSQL) | Distinguer *déployé* / *prévu* |

## Durcissement technique

- Mettre l'accès jumpbox sous **NSG restreint** à l'IP de confiance, ou déployer **Bastion**.
- **Azure RBAC sous PIM** pour `Owner` (Entra ID P2 le permet).
- Activer **purge protection** et **diagnostic logs** du Key Vault → alimenter Sentinel.
- Activer les **logs de flux NSG** et les **journaux Firewall** → nouvelles règles KQL (T1021, T1041).
- Chiffrement *Encryption at host*, évaluation des mises à jour, Guest Configuration ([security-posture](./security-posture.md)).
- Terraform : rôle de moindre privilège pour `apply`, *backend* distant verrouillé.

## Évolutions possibles

| Priorité | Évolution | Intérêt |
| :-: | :--- | :--- |
| Haute | Terraform + GitHub Actions OIDC + Checkov/Trivy | Déploiements reproductibles et vérifications automatisées |
| Haute | Règles KQL supplémentaires et playbook Logic App | Détection et réponse aux incidents |
| Moyenne | Storage et PostgreSQL derrière des Private Endpoints | Compléter l'architecture cible |
| Moyenne | Azure Bastion | Éviter une IP publique pour l'administration |
| Basse | Étiquettes Purview et BitLocker via Intune | Renforcer la protection des données |
| Basse | Traduction anglaise du README | Présenter le projet à un public plus large |
