# 02 — Appareils, Intune, Autopilot et Purview DLP (`02-endpoints-m365`)

Ce module décrit la gestion des appareils Windows, les protections BYOD et les règles DLP testées dans le lab.

## Objectifs

1. **MDM (Intune)** : enrôler Windows 11, durcir (Settings Catalog), déployer sans intervention, évaluer la conformité en continu.
2. **Autopilot** : déploiement *zero-touch*, compte standard sans droits administrateur local.
3. **MAM (BYOD)** : protéger Outlook / Teams / OneDrive sur terminaux personnels **sans** contrôler l'appareil.
4. **M365 & Purview DLP** : sécuriser messagerie et partage, bloquer la fuite de données de cartes bancaires.

## Configurations décrites

| Domaine | Élément | Détail |
| :--- | :--- | :--- |
| Durcissement | `CFG - Bloquer Cles USB` | Settings Catalog (Windows 10 et ultérieur) — blocage des supports amovibles |
| Applications | Mozilla Firefox | Déploiement silencieux — *Microsoft Store app (new)* |
| Conformité | `COMP - Securite Windows 11` | Politique de conformité, couplée à CA « appareil conforme » ([module 01](../01-identity-entra/)) |
| Autopilot | `AP Deploiement Standard Windows 11` | User-driven, Entra ID joined, utilisateur standard |
| MAM BYOD | Protection d'applications | Pas de sauvegarde cloud personnelle, pas de copier-coller vers apps non gérées, PIN applicatif |
| Exchange | Boîte partagée `supportit@…` | Sans licence dédiée |
| SharePoint / OneDrive | Partage externe | Limité aux invités authentifiés (*New and existing guests*) |
| Purview DLP | Politique PCI DSS | Exchange, Teams, SharePoint, OneDrive — blocage des numéros de carte |

## Vérifications

- L'appareil `vm-win11-zt` apparaît **enrôlé et conforme** (capture 01).
- Un poste **non conforme** perd l'accès aux ressources → scénario 1 du module [06](../06-attack-and-harden/).
- Les données de test DLP sont **fictives** (aucune vraie donnée de carte).

## Captures à intégrer

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `01-intune-enrolled-devices.png` | Appareils Windows 11 enrôlés/conformes |
| `02-intune-gpo-usb-block.png` | Profil de blocage USB |
| `03-intune-app-deployment.png` | Déploiement silencieux de Firefox |
| `04-intune-compliance-policy.png` | Politique de conformité Windows 11 |
| `05-windows-autopilot-profile.png` | Profil Autopilot |
| `06-intune-mam-app-protection.png` | Politique MAM (BYOD) |
| `07-m365-exchange-sharepoint.png` | Boîte partagée + durcissement du partage |
| `08-purview-dlp-policy.png` | Politique DLP PCI DSS |

## Exports (`exports/`)

| Fichier | Contenu |
| :--- | :--- |
| `Compliance Policy Profiles_….csv` | 1 politique de conformité Windows 10/11 |
| `Configuration profiles_….csv` | 1 profil Settings Catalog |
| `Client apps_….csv` | Application Firefox déployée |
| `DevicesWithInventory_….zip` | Inventaire des appareils *(contient des identifiants : pseudonymiser)* |

## Limites

- Lab à un seul poste Windows : la conformité à grande échelle (groupes, rings de mise à jour) n'est pas couverte.
- BitLocker et la protection des étiquettes de sensibilité Purview sont des **évolutions possibles** (voir [roadmap](../docs/roadmap.md)).

## Étape suivante

Réseau Hub & Spoke : [`03-network-hub-spoke`](../03-network-hub-spoke/).
