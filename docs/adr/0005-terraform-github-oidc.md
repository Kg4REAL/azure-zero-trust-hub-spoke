# ADR-0005 : Terraform et GitHub Actions avec fédération OIDC

- **Date** : décembre 2026
- **Statut** : proposé

## Contexte
L'infrastructure a été construite à la main. Elle doit devenir reproductible, et le pipeline ne doit pas contenir de secret durable.

## Options envisagées
1. Scripts `az` manuels.
2. Terraform + GitHub Actions avec **client secret** stocké dans les secrets GitHub.
3. Terraform + GitHub Actions avec **identité fédérée (OIDC)**.

## Décision
Option **3** : l'App Registration `GitHub-Actions-OIDC-ZT` reçoit une identité fédérée liée au dépôt ; aucun `CLIENT_SECRET`. Rôle initial `Reader`, à élargir au strict nécessaire pour `apply`.

## Conséquences
- Aucun secret client statique n'est nécessaire ; les déploiements peuvent être associés au dépôt.
- Il reste à configurer le sujet du jeton, un environnement protégé et un backend distant pour l'état Terraform.
