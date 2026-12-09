| Source | Destination | Service | Autorisation |
| :--- | :--- | :--- | :--- |
| USERS | SERVICES | DNS | Allow |
| USERS | SERVICES | DHCP | Allow |
| USERS | SERVICES | HTTP / Web / NAS | Allow |
| USERS | ADMIN | Tous | Deny |
| USERS | FIREWALL | Ping / ICMP | Allow |
| SERVICES | ADMIN | Logs (RSyslog) | Allow |
| SERVICES | ADMIN | Supervision (Zabbix) | Allow |
| SERVICES | USERS | Tous (hors réponses) | Deny |
| ADMIN | SERVICES | Supervision / Admin | Allow |
| ADMIN | USERS | Diagnostic / Admin | Allow |
| ADMIN | FIREWALL | Ping / Admin | Allow |
| FIREWALL | ADMIN (RSyslog) | Logs (UDP 514) | Allow |
| TOUS | EXTÉRIEUR | Extérieur | Deny |
| TOUS | TOUS | Tout le reste | Deny |
