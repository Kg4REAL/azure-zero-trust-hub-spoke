# Correspondance MITRE ATT&CK

Cette correspondance est indicative : elle relie chaque technique étudiée aux contrôles de prévention, aux détections et aux éléments de preuve prévus.

| Technique | Tactique | Scénario / contexte | Prévention | Détection | Module |
| :--- | :--- | :--- | :--- | :--- | :---: |
| **T1078** Valid Accounts (T1078.004 Cloud Accounts) | Initial Access / Privilege Escalation | Usage du compte break-glass, vol d'identifiants admin | PIM, MFA, CA04 | Règle Sentinel *Break-Glass* (High) | 01 · 05 |
| **T1110** Brute Force | Credential Access | Attaque sur `user.test` | Smart Lockout, CA01 | Règle Sentinel ≥ 5 échecs / 5 min | 05 · 06 |
| **T1021** Remote Services | Lateral Movement | Scan depuis `vm-app-prod` vers `10.1.3.4` | NSG refus par défaut | Logs de flux NSG *(à activer)* | 03 · 06 |
| **T1041** Exfiltration Over C2 Channel / **T1071** Application Layer Protocol | Exfiltration / C2 | Sortie HTTP non autorisée | UDR + Azure Firewall FQDN | Journaux Firewall | 03 · 06 |
| **T1555.006** Cloud Secrets Management Stores | Credential Access | Lecture du Key Vault depuis Internet | Private Endpoint, accès public coupé, RBAC | Diagnostic logs Key Vault *(à activer)* | 04 · 06 |
| **T1052.001** Exfiltration over USB | Exfiltration | Copie de données sur support amovible | Profil Intune de blocage USB | Conformité Intune | 02 |
| **T1048** Exfiltration Over Alternative Protocol | Exfiltration | Envoi de numéros de carte | Politique DLP PCI DSS | Alertes Purview | 02 |

## Couverture et trous

- **Détection personnalisée présente** : T1078, T1110.
- **Prévention seulement** : T1021, T1041/T1071, T1555.006, T1052.001, T1048. Les règles KQL associées aux flux NSG, au Firewall et au Key Vault restent à ajouter.
- **Pistes de détection** : accès au Key Vault depuis une identité inattendue, élévation PIM hors horaires et création d'une règle CA.
