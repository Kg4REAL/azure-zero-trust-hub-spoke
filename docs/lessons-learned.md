# Leçons tirées du lab

Voici les problèmes rencontrés pendant la configuration et les décisions prises pour y répondre. Cette liste évoluera au fil des tests.

## Vérifier les règles NSG créées par défaut
**Contexte** : création de `vm-linux-prod` via le portail.
**Symptôme** : règle `default-allow-ssh` source *Any* présente.
**Correction** : restreindre la source ou supprimer la règle ; accès uniquement via le hub.
**À retenir** : ne jamais faire confiance aux règles par défaut des assistants de création.

## Le peering n'isole pas les réseaux
**Contexte** : liaison `vnet-hub` ↔ `vnet-spoke-prod`.
**Cause** : le trafic entre réseaux appairés est autorisé par défaut.
**Correction** : NSG par sous-réseau en refus par défaut (`Deny-All-Inbound-ZT`).

## Vérifier les régions autorisées par l'abonnement
**Contexte** : *Azure for Students* n'autorise que certaines régions.
**Symptôme** : échec de déploiement sur une région non autorisée.
**Correction** : privilégier Spain Central ; l'exception du poste Windows reste à justifier dans la documentation sur l'[architecture](./architecture.md).
**Piège** : un service manquant dans la région impose de vérifier la disponibilité avant de concevoir (et une VM s'est retrouvée en France Central).

## Les droits Entra dépendent du tenant
**Symptôme** : erreurs *401 / insufficient privileges* sur les pages Entra.
**Correction** : travailler sur un tenant de laboratoire avec essais P2 / E5.

## La réponse HTTP 470 du Firewall est attendue
**Symptôme** : `curl` renvoie `470 Action: Deny. Reason: No rule matched`.
**Cause** : réponse du Firewall à une requête HTTP non autorisée par une règle applicative — comportement attendu, preuve de l'efficacité du filtrage.

## Surveiller les services facturés à l'heure
**Leçon** : Firewall et IP publiques ne restent jamais allumés ; budget et alertes **avant** de déployer.

## Ce que je changerais la prochaine fois
<!-- À compléter avec les changements tirés de tes prochains tests. -->
