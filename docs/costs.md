# Coûts du laboratoire

Le lab utilise un crédit d'essai. Pour limiter les dépenses :

- Le budget et les alertes sont créés avant les déploiements (voir [`00-scoping`](../00-scoping/)).
- Les services facturés à l'heure sont utilisés pendant des sessions courtes, puis supprimés avec leurs IP publiques.
- Les VMs sont désallouées après les tests ; leurs disques restent facturés. L'export consulté indiquait trois VMs désallouées.
- Le crédit restant est vérifié à la fin de chaque session.

| Ressource | Facturation | Pratique appliquée | Durée de la session |
|---|---|---|---|
| Azure Firewall | à l'heure | déployer, tester, supprimer | <!-- TODO --> |
| Bastion | à l'heure | non déployé (jumpbox utilisé à la place) | — |
| NAT Gateway | à l'heure + données | <!-- TODO --> | <!-- TODO --> |
| Private Endpoints | à l'heure | <!-- TODO --> | <!-- TODO --> |
| Sentinel / Log Analytics | volume ingéré | plafond d'ingestion journalier | <!-- TODO --> |
| Defender for Cloud (plans payants) | par ressource | **non activés** (Foundational CSPM seul) | — |

**Coût total constaté** : <!-- TODO : à lire dans Cost Management -->

## Mesures de réduction des coûts

| Levier | Effet |
| :--- | :--- |
| VM `Standard_B2ts_v2` (burstable) pour Linux | Coût horaire minimal |
| Firewall supprimé hors tests | Évite le plus gros poste horaire |
| Pas de Bastion | Économie ; compensée par un jumpbox restreint |
| Defender plans payants éteints | Écarts documentés dans [security-posture](./security-posture.md) |

Commandes de nettoyage : [runbook](./runbook.md).
