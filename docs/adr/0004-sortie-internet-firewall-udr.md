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
- Le filtrage par FQDN et le refus par défaut ont été vérifiés (`HTTP 470`).
- Le Firewall est facturé à l'heure ; il est déployé uniquement pendant les tests.
- Il reste à préciser comment la NAT Gateway est utilisée avec l'UDR sur chaque sous-réseau.
