# 07 — Infrastructure as Code et CI/CD sans secret (`07-iac-cicd`)

Ce module n'est pas encore implémenté. Il décrit l'approche prévue pour gérer l'infrastructure avec Terraform et GitHub Actions.

## Objectifs

1. **Terraform** : décrire de façon reproductible RG, VNets Hub & Spoke, NSG, Key Vault et Private Endpoints.
2. **GitHub Actions + OIDC** (*Workload Identity Federation*) : `plan` / `apply` sans aucun `CLIENT_SECRET` stocké ([ADR-0005](../docs/adr/0005-terraform-github-oidc.md)).
3. **Sécuriser la chaîne** : analyse statique du code d'infrastructure avant déploiement.

## Avancement

- [x] Architecture cible et IPAM validés en laboratoire
- [x] Exports de référence consultés (voir le [module réseau](../03-network-hub-spoke/README.md))
- [x] App Registration `GitHub-Actions-OIDC-ZT` créée (rôle `Reader` sur l'abonnement)
- [ ] Code Terraform (`terraform/`) — réseau, Key Vault, Private Endpoint
- [ ] Workflow `.github/workflows/deploy.yml`
- [ ] Scans Checkov / Trivy intégrés

## Structure envisagée

```text
07-iac-cicd/
├── terraform/
│   ├── main.tf  providers.tf  variables.tf  outputs.tf
│   └── modules/ network/ keyvault/ monitoring/
└── .github/workflows/deploy.yml   # (à la racine du dépôt)
```

## Pipeline envisagé

`fmt` → `validate` → `tflint` → **Checkov / Trivy** → `plan` (sur Pull Request) → **approbation** → `apply` (sur `main`, environnement protégé).

## Points à traiter

- Le rôle `Reader` ne permet que `plan` : prévoir un rôle de moindre privilège (ex. `Contributor` limité aux RG du lab) pour `apply`.
- État Terraform (`*.tfstate`) : **jamais** dans Git (déjà dans `.gitignore`) → *backend* distant (Storage Account + verrouillage).
- Le Firewall et les Private Endpoints coûtent à l'heure : prévoir un `terraform destroy` en fin de session.
