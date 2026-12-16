# Modèle de menaces STRIDE

| Composant | Menace (STRIDE) | Scénario | Mesure en place | Preuve / étape |
|---|---|---|---|---|
| Compte administrateur | Elevation of privilege | Vol d'identifiants d'un admin | PIM (JIT), MFA, accès conditionnel, CA04 | 01 |
| Compte break-glass | Spoofing | Usage non autorisé | Alerte Sentinel sur toute connexion | 05 |
| VM applicative | Tampering / Info disclosure | Mouvement latéral depuis le hub | NSG par sous-réseau, refus par défaut | 03 · 06 |
| Key Vault | Information disclosure | Lecture du secret depuis Internet | Private Endpoint, RBAC, accès public coupé | 04 · 06 |
| Sorties Internet | Exfiltration | Connexion sortante non contrôlée | UDR vers le Firewall, règles FQDN | 03 · 06 |
| Comptes utilisateurs | Spoofing | Brute force / password spraying | Smart Lockout, MFA, règle KQL T1110 | 05 · 06 |
| Poste de travail | Info disclosure | Poste compromis ou non conforme | Conformité Intune + CA « appareil conforme » | 02 · 06 |
| Données sensibles (cartes) | Info disclosure | Envoi de PAN par mail/Teams/SharePoint | Politique DLP Purview PCI DSS | 02 |
| Supports amovibles | Info disclosure | Copie sur clé USB | Profil Intune de blocage | 02 |
| Journaux | Repudiation | Effacement de traces | Envoi vers Log Analytics, audit PIM | 05 |
| Pipeline CI/CD | Elevation of privilege | Vol d'un secret de déploiement | OIDC fédéré (aucun secret stocké) | 07 *(prévu)* |
| Dépôt Git public | Info disclosure | Fuite d'identifiants dans les exports | `sanitize.py`, `check-repo.sh`, `.gitignore` | [repo-hygiene](./repo-hygiene.md) |

## Risques résiduels

- Le break-glass est un compte **permanent** exclu du MFA : sa surveillance et ses tests réguliers sont indispensables (voir le [module Identités](../01-identity-entra/README.md)).
- Rôles Azure RBAC permanents (*Owner*) hors PIM.
- Plans Defender payants non activés (choix de coût).
