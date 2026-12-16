# Hygiène du dépôt

Les exports et captures d'un lab peuvent révéler des informations sur le tenant, les comptes et les ressources. N'ajouter que des exemples pseudonymisés.

Avant de publier, remplacer les UPN, domaines de tenant, GUID, IP publiques, noms de ressources et autres identifiants par des valeurs fictives cohérentes. Ne jamais publier de mots de passe, clés, jetons ou valeurs de secrets, même s'ils viennent d'un environnement de test.

## Vérifications avant publication

```bash
./scripts/sanitize.py                 # pseudonymise les exports-raw/
./scripts/check-repo.sh                # doit afficher OK
git diff --check
git diff --stat                        # relire
```

`sanitize.py` ne traite que les fichiers texte placés dans `exports-raw/` et écrit les résultats dans `exports/`. Il ne nettoie pas les fichiers déjà suivis dans `exports/`, les images ni les archives. Inspecter le contenu de chaque `.zip` et relire visuellement les captures, y compris les barres de compte, les journaux et les sorties de terminal. `check-repo.sh` ne peut pas vérifier ces contenus binaires.

Si un vrai secret a été publié, le révoquer ou le renouveler immédiatement. Pour les données déjà poussées, supprimer ou anonymiser le fichier dans le dernier commit ne suffit pas : l'historique Git doit également être nettoyé, puis les branches concernées repoussées de manière coordonnée.
