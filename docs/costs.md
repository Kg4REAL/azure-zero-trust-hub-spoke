# Coûts et FinOps

Le lab doit rester dans le crédit d'essai. Règles appliquées :

- Budget et alertes de coût créés **avant** tout déploiement (preuve : [`00-scoping`](../00-scoping/)).
- Services facturés à l'heure : déployés par **sessions courtes**, supprimés le jour même (ne pas oublier les IP publiques associées).
- VM désallouées après chaque test (le disque reste facturé) — état constaté dans l'export : **3 VMs sur 3 désallouées**.
- Contrôle du crédit restant à chaque fin de session.

| Ressource | Facturation | Pratique appliquée | Durée de la session |
|---|---|---|---|
| Azure Firewall | à l'heure | déployer, tester, supprimer | <!-- TODO --> |
| Bastion | à l'heure | non déployé (jumpbox utilisé à la place) | — |
| NAT Gateway | à l'heure + données | <!-- TODO --> | <!-- TODO --> |
| Private Endpoints | à l'heure | <!-- TODO --> | <!-- TODO --> |
| Sentinel / Log Analytics | volume ingéré | plafond d'ingestion journalier | <!-- TODO --> |
| Defender for Cloud (plans payants) | par ressource | **non activés** (Foundational CSPM seul) | — |

**Coût total constaté** : <!-- TODO : à lire dans Cost Management -->

## Leviers d'optimisation retenus

| Levier | Effet |
| :--- | :--- |
| VM `Standard_B2ts_v2` (burstable) pour Linux | Coût horaire minimal |
| Firewall supprimé hors tests | Évite le plus gros poste horaire |
| Pas de Bastion | Économie ; compensée par un jumpbox restreint |
| Defender plans payants éteints | Écarts documentés dans [security-posture](./security-posture.md) |

Commandes de nettoyage : [runbook](./runbook.md).
