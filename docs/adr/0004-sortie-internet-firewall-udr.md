# ADR-0004 : sortie Internet via Azure Firewall et UDR

- **Date** : décembre 2026
- **Statut** : accepté

## Contexte
Un serveur applicatif compromis ne doit pas pouvoir contacter librement Internet (exfiltration, C2). Le filtrage doit se faire au niveau des noms de domaine (L7).

## Options envisagées
1. Sortie directe avec seulement des NSG (filtrage IP/port).
2. NAT Gateway seule (IP de sortie stable, pas de filtrage).
3. **UDR `0.0.0.0/0` vers Azure Firewall** avec règles applicatives FQDN.

## Décision
Option **3** : route `rt-spoke-to-hub` sur `snet-app`, règles autorisant uniquement GitHub et Ubuntu.

## Conséquences
- ✅ Filtrage par FQDN, journalisation centralisée, refus par défaut prouvé (`HTTP 470`).
- ⚠️ Coût horaire élevé → Firewall déployé en sessions courtes.
- ⚠️ Cohabitation avec la NAT Gateway à clarifier (l'UDR prime pour le trafic sortant du sous-réseau).
