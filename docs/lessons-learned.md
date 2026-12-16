# Leçons apprises

> Brouillon pré-rempli à partir du déroulé du projet — **à relire et corriger avec tes mots** (symptôme réel, cause, correction).

## Le NSG par défaut d'une VM autorise SSH depuis n'importe où
**Contexte** : création de `vm-linux-prod` via le portail.
**Symptôme** : règle `default-allow-ssh` source *Any* présente.
**Correction** : restreindre la source ou supprimer la règle ; accès uniquement via le hub.
**À retenir** : ne jamais faire confiance aux règles par défaut des assistants de création.

## Le peering ouvre la circulation entre réseaux
**Contexte** : liaison `vnet-hub` ↔ `vnet-spoke-prod`.
**Cause** : le trafic entre réseaux appairés est autorisé par défaut.
**Correction** : NSG par sous-réseau en refus par défaut (`Deny-All-Inbound-ZT`).

## Les régions sont contraintes par l'abonnement
**Contexte** : *Azure for Students* n'autorise que certaines régions.
**Symptôme** : échec de déploiement sur une région non autorisée.
**Correction** : tout concentrer en Spain Central ([ADR-0001](./adr/0001-regions-et-politique.md)).
**Piège** : un service manquant dans la région impose de vérifier la disponibilité avant de concevoir (et une VM s'est retrouvée en France Central).

## Un tenant scolaire ne donne pas les droits d'administration Entra
**Symptôme** : erreurs *401 / insufficient privileges* sur les pages Entra.
**Correction** : travailler sur un tenant de laboratoire avec essais P2 / E5.

## Le Firewall répond « HTTP 470 » : ce n'est pas une panne
**Symptôme** : `curl` renvoie `470 Action: Deny. Reason: No rule matched`.
**Cause** : réponse du Firewall à une requête HTTP non autorisée par une règle applicative — comportement attendu, preuve de l'efficacité du filtrage.

## Les services horaires coûtent plus que tout le reste
**Leçon** : Firewall et IP publiques ne restent jamais allumés ; budget et alertes **avant** de déployer.

## Ce que je ferais autrement
<!-- TODO : 3 points personnels (ex. Terraform dès le départ, nommage cohérent des politiques CA, captures au fil de l'eau) -->
