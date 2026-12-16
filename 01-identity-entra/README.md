# 01 — Identités, PIM & Accès Conditionnel (`01-identity-entra`)

> **Piliers Zero Trust : Identité** · *Verify explicitly* · *Least privilege*

## 🎯 Objectifs

1. **Supprimer les privilèges permanents** : rôles critiques en mode *Éligible*, activés à la demande (JIT) avec justification, MFA et expiration automatique.
2. **Décider à chaque accès** selon l'identité, le MFA, le risque, la localisation et la conformité de l'appareil.
3. **Rester résilient** : compte *break-glass* surveillé ([ADR-0002](../docs/adr/0002-break-glass.md)), Identity Protection, SSO moderne (OIDC / SAML).

## 🔐 Contrôles déployés

### Privileged Identity Management (PIM)
- Rôle **Global Administrator** attribué en **éligible** (pas de droit permanent pour l'administration quotidienne).
- Activation limitée dans le temps (2 h), avec **MFA** et **justification** ; l'historique d'audit fait foi (capture 02).

### Compte break-glass
- Compte cloud natif **exclu des politiques CA** pour garantir l'accès en cas de panne MFA/SSO.
- Toute connexion réussie déclenche une alerte *High* dans Sentinel (règle T1078 — module [05](../05-secops-monitoring/)).

### Named Locations
- Emplacement de confiance **Bureau Dakar** (IP publique) + groupe de pays non autorisés.

### Politiques d'Accès Conditionnel (états lus dans les exports JSON)

| Politique | Cible | Condition | Contrôle | État |
| :--- | :--- | :--- | :--- | :---: |
| **CA01 — Exiger MFA (Zero Trust)** | Tous les utilisateurs (2 exclusions dont le break-glass) | Toutes applications | Exiger MFA | ✅ Activée |
| **CA02 — Bloquer risque de connexion élevé** | Tous les utilisateurs (2 exclusions) | Risque de connexion `high` *(Identity Protection, P2)* | Bloquer | ✅ Activée |
| **CA03 — Bloquer pays interdits** | Tous les utilisateurs (2 exclusions) | Localisation = pays non autorisés | Bloquer | ⏸️ **Désactivée** dans l'export |
| **CA04 — Admin uniquement depuis Dakar** | Rôles d'administration | Toute localisation **sauf** *Bureau Dakar* | Bloquer | ✅ Activée |
| **CA — Exiger PC conforme** | Tous les utilisateurs (1 exclusion) | Toutes applications | Appareil marqué **conforme** (Intune) | ✅ Activée |

> 💡 Cohérence à soigner : renommer la dernière politique en **CA05** et préciser pourquoi CA03 est désactivée (test, risque de verrouillage, ou à réactiver).

### SSO
- Application **OIDC** (App Registration) et application **SAML** (Enterprise App) enregistrées et testées.
- Une App Registration **`GitHub-Actions-OIDC-ZT`** (fédération GitHub → Entra) est déjà présente et sert de base au module [07](../07-iac-cicd/).

## 🔬 Validation

| Test | Résultat attendu | Où le voir |
| :--- | :--- | :--- |
| Activation PIM d'un rôle | Justification + MFA demandés, expiration auto | `02-pim-audit-history.png` |
| Connexion depuis un poste non conforme | Accès refusé par CA | [`06-attack-and-harden`](../06-attack-and-harden/) scénario 1 |
| Échecs de connexion répétés | Smart Lockout + alerte Sentinel | scénario 5 |

## 📸 Preuves

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `screenshots/01-conditional-access-policies.png` | Politiques CA actives |
| `screenshots/02-pim-audit-history.png` | Élévation JIT et traçabilité PIM |
| `screenshots/03-identity-protection-risks.png` | Surveillance des risques utilisateurs/connexions |
| `screenshots/04-named-locations-dakar.png` | Emplacement de confiance déclaré |
| `screenshots/05-sso-oidc-saml-apps.png` | Applications SSO OIDC et SAML |

## 📦 Exports

| Fichier | Politique |
| :--- | :--- |
| `exports/CA01 - Exiger MFA (Zero Trust).json` | CA01 |
| `exports/2. CA02 - Bloquer Risque de Connexion Eleve.json` | CA02 |
| `exports/CA03 - Bloquer Pays Interdits.json` | CA03 *(désactivée)* |
| `exports/CA04 - Admin uniquement depuis Dakar.json` | CA04 |
| `exports/CA - Exiger PC Conforme.json` | CA « appareil conforme » |

## ⚠️ Limites & non démontré

- **Blocage de l'authentification héritée (*Legacy Authentication*)** et **Access Reviews** : ces éléments étaient mentionnés mais n'ont ni export ni capture — à ajouter (recommandé : CA06 *Block legacy auth*) ou à retirer.
- Les rôles **Azure RBAC** (ex. *Owner* sur l'abonnement) sont distincts des rôles Entra gérés par PIM : voir [roadmap](../docs/roadmap.md).
- Les JSON contiennent des identifiants d'objet et le domaine du tenant : [pseudonymiser](../docs/repo-hygiene.md).

## ➡️ Suite

Postes et données : [`02-endpoints-m365`](../02-endpoints-m365/).
