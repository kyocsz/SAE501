# Infrastructure Réseau & Conteneurs Docker

Ce dépôt documente l'architecture réseau d'une infrastructure conteneurisée sous Docker, segmentée en trois zones distinctes (`USERS`, `SERVICES`, `ADMIN`) pour garantir l'isolation et la sécurité des flux.

---

## Topologie Globale

```text
                       [ Firewall / Routeur ]
                 ┌───────────────┼───────────────┐
                 │               │               │
         .10.254 │       .20.254 │       .30.254 │
                 ▼               ▼               ▼
          ┌─────────────┐ ┌─────────────┐ ┌─────────────┐
          │    USERS    │ │  SERVICES   │ │    ADMIN    │
          │ .10.0/24    │ │ .20.0/24    │ │ .30.0/24    │
          └──────┬──────┘ └──────┬──────┘ └──────┬──────┘
                 │               │               │
                 ├─ Client (.100)├─ Flask (.10)  ├─ Zabbix-web (.10)
                 └─ DNS (.53)    ├─ DHCP (.30)   ├─ Zabbix-srv (.11)
                                 ├─ NAS (.40)    ├─ RSyslog (.20)
                                 └─ DNS (.53)    └─ DNS (.53)
```

---

## Plan d'Adressage

L'ensemble de l'infrastructure repose sur la plage d'adressage privée `192.168.0.0/16`, découpée en trois sous-réseaux `/24` :

| Réseau | Sous-réseau | Passerelle | Rôle |
| :--- | :--- | :--- | :--- |
| **USERS** | `192.168.10.0/24` | `192.168.10.254` | Zone des postes clients et utilisateurs |
| **SERVICES** | `192.168.20.0/24` | `192.168.20.254` | Zone hébergeant les applications et services communs |
| **ADMIN** | `192.168.30.0/24` | `192.168.30.254` | Zone dédiée à la supervision et la gestion des logs |

---

## Inventaire des Conteneurs

> **Note :** Les conteneurs **Firewall** et **DNS** sont multi-homés (connectés simultanément aux trois réseaux).

| Conteneur | Réseau(x) | Adresse(s) IP | Rôle / Service |
| :--- | :--- | :--- | :--- |
| **Firewall** | `USERS` / `SERVICES` / `ADMIN` | `192.168.10.254`<br>`192.168.20.254`<br>`192.168.30.254` | Routage inter-VLAN et filtrage des flux |
| **DNS** | `USERS` / `SERVICES` / `ADMIN` | `192.168.10.53`<br>`192.168.20.53`<br>`192.168.30.53` | Résolution de noms interne |
| **Client Alpine** | `USERS` | `192.168.10.100` | Poste client léger pour les tests réseau |
| **Page web Flask** | `SERVICES` | `192.168.20.10` | Application web principale |
| **DHCP** | `SERVICES` | `192.168.20.30` | Attribution dynamique des configurations IP |
| **Filebrowser** | `SERVICES` | `192.168.20.40` | Interface web de gestion de fichiers (NAS) |
| **Zabbix-web** | `ADMIN` | `192.168.30.10` | Interface front-end de supervision |
| **Zabbix-server** | `ADMIN` | `192.168.30.11` | Moteur central de collecte et d'alerting |
| **RSyslog** | `ADMIN` | `192.168.30.20` | Serveur de centralisation des journaux (logs) |

---

## Politique de Sécurité & Matrice des Flux

> *Cette section sera mise à jour une fois les règles de filtrage du pare-feu définies.*

| Source | Destination | Protocole / Port | Action | Justification |
| :--- | :--- | :--- | :---: | :--- |
| *À définir* | *À définir* | *À définir* | 🟢 / 🔴 | *À définir* |
