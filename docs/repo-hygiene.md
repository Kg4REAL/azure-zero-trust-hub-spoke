# Hygiène du dépôt — publier sans fuite

Un lab de sécurité public doit lui-même être irréprochable. Un contrôle des fichiers de l'archive a relevé les points suivants à traiter **avant publication** :

| Constat | Où | Risque | Action |
| :--- | :--- | :--- | :--- |
| UPN réel d'un compte (domaine `onmicrosoft.com` du tenant) | Exports CSV de Sentinel, logs brute force, politiques RBAC | Révèle le tenant et une adresse personnelle | Remplacer par `user.test@<tenant>.onmicrosoft.com` |
| Identifiant réel codé en dur dans une requête KQL | `01-detect-breakglass-login.kql` (version assainie fournie) | Cible d'attaque (phishing, spraying) | Utiliser une variable / un *watchlist* |
| **GUID** (abonnement, tenant, objets) | JSON des politiques CA, CSV Policy/RBAC/Defender, `topology.svg` | Cartographie du tenant | Passer `scripts/sanitize.py` puis `check-repo.sh` |
| **IP publiques** (jumpbox, poste Windows) | `AzureVirtualMachines.csv` | Exposition directe | Remplacer par `203.0.113.x` (plage de documentation) |
| Identifiants dans les archives `.zip` | `DevicesWithInventory_….zip`, export ARM | Fuites cachées | Contrôler le contenu avant de committer |
| Captures d'écran | tous les modules | E-mails, IDs, onglets visibles | Suivre [screenshots-guide](./screenshots-guide.md) |

## Procédure avant chaque `git push`

```bash
./scripts/sanitize.py exports-raw/ …   # pseudonymise
./scripts/check-repo.sh                # doit afficher OK
exiftool -all= -overwrite_original **/*.png
git diff --stat                        # relire
```

> 🔁 Si un identifiant réel a déjà été poussé : **le changer / faire une rotation**, puis purger l'historique Git (`git filter-repo`). Supprimer le fichier ne suffit pas.

Rappel : le pare-feu et les Private Endpoints sont supprimés après les tests, mais les identifiants de tenant restent exploitables pour la reconnaissance.
