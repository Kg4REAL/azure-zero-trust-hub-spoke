# Correspondance avec les principes Zero Trust

Les contrôles du lab sont regroupés selon les trois principes Microsoft : **Verify explicitly**, **Use least privilege** et **Assume breach**.

## Par pilier

| Pilier | Contrôles mis en œuvre | Module | Preuve |
| :--- | :--- | :---: | :--- |
| **Identités** | MFA, PIM (JIT), Conditional Access, Identity Protection, break-glass, SSO OIDC/SAML | 01 | JSON CA, captures PIM/IdP |
| **Appareils** | Enrôlement Intune, conformité, blocage USB, Autopilot | 02 | Captures + CSV Intune |
| **Applications** | MAM BYOD, déploiement silencieux, OIDC/SAML | 01 · 02 | Captures MAM/SSO |
| **Données** | DLP Purview PCI DSS, partage externe restreint, Key Vault + Private Endpoint | 02 · 04 | Capture DLP, RBAC CSV |
| **Infrastructure** | Azure Policy, Defender for Cloud, Arc, identités managées | 00 · 04 · 05 | Exports Defender |
| **Réseau** | Hub & Spoke, NSG, Firewall FQDN, UDR, Private DNS | 03 | Captures + topologie |
| **Visibilité & automatisation** | Sentinel, KQL, MITRE, (Terraform à venir) | 05 · 07 | Requêtes KQL |

## Par principe

| Principe | Exemples concrets |
| :--- | :--- |
| **Verify explicitly** | CA01 (MFA), CA02 (risque), CA04 (admin depuis Dakar), CA « appareil conforme » |
| **Least privilege** | PIM éligible 2 h, `Key Vault Secrets User` pour la VM, NSG refus par défaut |
| **Assume breach** | Sortie filtrée, secrets sans mot de passe, alerte break-glass, règle brute force, 5 scénarios d'attaque |
