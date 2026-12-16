# 03 — Réseau Hub & Spoke, pare-feu, UDR et DNS privé (`03-network-hub-spoke`)

Ce module présente la séparation entre le hub et le réseau applicatif, ainsi que le filtrage des flux et la résolution DNS privée.

## Objectifs

1. **Isoler** administration (`vnet-hub`) et charges applicatives (`vnet-spoke-prod`) reliés par **VNet Peering**.
2. **Inspecter** tout le trafic sortant : UDR `0.0.0.0/0` → Azure Firewall (`10.0.3.4`).
3. **Filtrer en L7 (FQDN)** : HTTPS autorisé uniquement vers `github.com`, `*.github.com`, `ubuntu.com`, `*.ubuntu.com` ; tout le reste est refusé.
4. **Résoudre en privé** : zones Private DNS `zerotrust.internal` (auto-registration) et `privatelink.vaultcore.azure.net`.

## Plan d'adressage (IPAM)

| Réseau / sous-réseau | CIDR | Rôle |
| :--- | :--- | :--- |
| `vnet-hub` | `10.0.0.0/16` | Hub central |
| ↳ `snet-mgmt` | `10.0.0.0/24` | Jumpbox SSH `vm-hub-jumpbox` (`10.0.0.4`) |
| ↳ `AzureFirewallSubnet` | `10.0.3.0/26` | Azure Firewall `fw-zt-hub` (`10.0.3.4`) |
| `vnet-spoke-prod` | `10.1.0.0/16` | Production isolée |
| ↳ `snet-app` | `10.1.2.0/24` | `vm-app-prod` (`10.1.2.4`), route `rt-spoke-to-hub` |
| ↳ `snet-db` | `10.1.3.0/24` | Private Endpoints PaaS (`10.1.3.4`) |

## Flux réseau

```text
Admin ──SSH──► vm-hub-jumpbox ──peering──► vm-app-prod (10.1.2.4)
vm-app-prod ──0.0.0.0/0 (UDR)──► Azure Firewall (10.0.3.4) ──► Internet (FQDN autorisés uniquement)
vm-app-prod ──► privatelink.vaultcore.azure.net ──► 10.1.3.4 (Private Endpoint Key Vault)
```

## Vérifications

Depuis `vm-app-prod` :
- `curl` vers un domaine **autorisé** → `HTTP/2 200`.
- `curl` vers un domaine **non listé** → `HTTP/1.1 470 — Action: Deny. Reason: No rule matched` (réponse générée par le Firewall).

## Captures à intégrer

| Fichier | Ce qu'il prouve |
| :--- | :--- |
| `01-hub-spoke-topology.png` | Peering et topologie |
| `02-azure-firewall-overview.png` | Firewall déployé, IP privée `10.0.3.4` |
| `03-udr-route-table.png` | Route `0.0.0.0/0` → `10.0.3.4` |
| `04-firewall-fqdn-rules.png` | Règles applicatives *Allow GitHub/Ubuntu* |
| `05-private-dns-zones.png` | Zones DNS privées liées aux VNets |
| `06-firewall-curl-test.png` | Preuve CLI : `200` vs `470 Deny` |

## Exports

| Fichier | Contenu |
| :--- | :--- |
| `topology.svg` | Topologie exportée depuis Azure |
| `AzureVirtualMachines.csv` | 3 VMs (`vm-hub-jumpbox`, `vm-app-prod`, `vm-win11-zt`), toutes désallouées — `vm-app-prod` sans IP publique ; jumpbox et poste Windows avec IP publique *(à pseudonymiser)* |
| `AzureprivateDnsZones.csv` | Les 2 zones Private DNS |
| `azure-zero-trust-hub-spoke.zip` | Export de modèle ARM *(vérifier qu'il contient bien Firewall + Policy)* |

## Points à vérifier

- **Firewall éphémère** : déployé pour les tests puis supprimé (coût horaire). Les exports/captures sont donc la preuve de référence.
- **NAT Gateway et UDR** : sur un sous-réseau dont la route par défaut pointe vers un Firewall, le trafic suit l'UDR. Préciser dans la doc **quel sous-réseau** utilise réellement la NAT Gateway et pourquoi.
- Le schéma d'architecture mentionne **Azure Bastion** alors que l'accès réellement déployé est un **jumpbox avec IP publique** : documenter la restriction NSG (source = IP de confiance) ([docs/architecture.md](../docs/architecture.md)).
- `vm-win11-zt` est en **France Central** alors que le reste du lab est en Spain Central : documenter cette exception dans la [feuille de route](../docs/roadmap.md) ou redéployer.

## Étape suivante

Secrets et Private Endpoint : [`04-data-private-endpoints`](../04-data-private-endpoints/).
