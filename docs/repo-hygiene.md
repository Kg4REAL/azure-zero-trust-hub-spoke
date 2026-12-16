# Hygiène du dépôt

Les exports et captures du lab peuvent contenir des informations sur le tenant. Avant de publier des fichiers, vérifier les points suivants :

| Constat | Où | Risque | Action |
| :--- | :--- | :--- | :--- |
| UPN réel d'un compte (domaine `onmicrosoft.com` du tenant) | Exports CSV de Sentinel, logs brute force, politiques RBAC | Révèle le tenant et une adresse personnelle | Remplacer par `user.test@<tenant>.onmicrosoft.com` |
| Identifiant réel codé en dur dans une requête KQL | `01-detect-breakglass-login.kql` (version assainie fournie) | Cible d'attaque (phishing, spraying) | Utiliser une variable / un *watchlist* |
| **GUID** (abonnement, tenant, objets) | JSON des politiques CA, CSV Policy/RBAC/Defender, `topology.svg` | Cartographie du tenant | Passer `scripts/sanitize.py` puis `check-repo.sh` |
| **IP publiques** (jumpbox, poste Windows) | `AzureVirtualMachines.csv` | Exposition directe | Remplacer par `203.0.113.x` (plage de documentation) |
| Identifiants dans les archives `.zip` | `DevicesWithInventory_….zip`, export ARM | Fuites cachées | Contrôler le contenu avant de committer |
| Captures d'écran | tous les modules | E-mails, identifiants et autres informations visibles | Relire chaque capture avant publication et supprimer ses métadonnées |

## Vérifications avant publication

```bash
./scripts/sanitize.py                 # pseudonymise les exports-raw/
./scripts/check-repo.sh                # doit afficher OK
exiftool -all= -overwrite_original **/*.png
git diff --stat                        # relire
```

Si un identifiant réel a déjà été poussé, il faut le révoquer ou le faire tourner, puis nettoyer l'historique Git avec `git filter-repo`. Supprimer le fichier du dernier commit ne suffit pas.

La suppression du pare-feu et des Private Endpoints après les tests ne retire pas les identifiants du tenant présents dans les exports.
