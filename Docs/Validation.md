# Test et validation du projet

Ce document fait un récapitulatif de tous les test effectué pour valider les points importants du projet, il liste les commandes à effectué pour faire les vérifications et le résultat de ces commandes pour notre projet.

## Le fonctionnement

### Démarrage des conteneurs

```bash
docker compose up -d
docker ps
```

Résultat obtenu :

| CONTAINER ID | IMAGE | COMMAND | CREATED | STATUS | PORTS | NAMES |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| `caf2a9cd85d6` | `web-web` | `"sh -c 'ip route rep…"` | 57 seconds ago | Up 56 seconds | `5000/tcp` | `web-web-1` |
| `5e108baa2067` | `rsyslog/syslog_appliance_alpine:latest` | `"/home/appliance/sta…"` | About a minute ago | Up About a minute | `0.0.0.0:514->514/tcp`, `0.0.0.0:514->514/udp`, `[::]:514->514/tcp`, `[::]:514->514/udp` | `rsyslog` |
| `a5e8e602058f` | `filebrowser/filebrowser:latest` | `"/bin/sh -c 'ip rout…"` | 18 hours ago | Up About a minute (healthy) | `80/tcp` | `filebrowser` |
| `461de979a6b4` | `lab/dnsmasq:latest` | `"dnsmasq --keep-in-f…"` | 19 hours ago | Up About a minute (healthy) | `53/tcp`, `53/udp` | `dns` |
| `5650049e2fef` | `firewall-firewall` | `"/loader.sh"` | 19 hours ago | Up About a minute | — | `firewall` |
| `9ec1e9a5a798` | `alpine:3.20` | `"sh -c 'apk add --no…"` | 3 days ago | Up 50 seconds | — | `client-users` |

### Accessibilité des services 

```
docker exec client-users curl -k https://web.internal:5000
docker exec client-users curl http://nas.internal
docker exec rsyslog ls /var/log/remote
```

Résultat obtenu :

```
<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mon appli Flask</title>
    <link rel="stylesheet" href="/static/style.css">
</head>
<body>
    <main>
        <h1>Bienvenue sur la première version de notre page web</h1>
        <p>Il y a pas grand chose à voir pour l'instant ...</p>
    </main>
</body>
</html>
```

```
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <meta http-equiv="X-UA-Compatible" content="IE=edge" />
    <meta
      name="viewport"
      content="width=device-width, initial-scale=1"
    />

    <title>
      File Browser
    </title>
```

```
drwx------    2 root     root          4096 Dec 17 12:23 client-users
drwx------    2 root     root          4096 Dec 17 12:23 dns
drwx------    2 root     root          4096 Dec 17 12:23 web
```

### Nom de domaine

```
for n in dns web nas zabbix logs; do
  echo "== $n.internal"
  docker exec client-users dig +short @192.168.10.53 $n.internal
done
```

Résultat obtenu :

```
== dns.internal
192.168.20.53
192.168.10.53
192.168.30.53
== web.internal
192.168.20.10
== nas.internal
192.168.20.40
== zabbix.internal
192.168.30.10
== logs.internal
192.168.30.20
```

### Conservation des données persistantes

Les données persistantes ne sont pas perdus au redémarrage des conteneurs car ils sont montés directement sur le disque de l'hôte (grâce à un bind mount dans le docker-compose.yml)

Extrait de la configuration du conteneur NAS qui monte un volume sur le disque directement :

```
volumes:
   - ./Files:/srv
   - ./filebrowser.db:/database/filebrowser.db
   - ./filebrowser.json:/.filebrowser.json
```

## Le réseau

### Communications autorisées

```
docker exec client-users ping -c 3 192.168.10.254
docker exec client-users dig +short @192.168.10.53 web.internal
docker exec client-users nc -zv -w 3 192.168.20.10 5000
docker exec client-users nc -zv -w 3 192.168.20.40 80
```

Résultat obtenu : 

```
PING 192.168.10.254 (192.168.10.254) 56(84) bytes of data.
64 bytes from 192.168.10.254: icmp_seq=1 ttl=64 time=0.065 ms
64 bytes from 192.168.10.254: icmp_seq=2 ttl=64 time=0.050 ms
64 bytes from 192.168.10.254: icmp_seq=3 ttl=64 time=0.032 ms
```

### Communications bloquées

```
docker exec client-users ping -c 2 -W 2 192.168.30.20
docker exec client-users nc -zv -w 3 192.168.30.10 8080
docker exec client-users nc -zv -w 3 192.168.20.10 22
```

Résultat obtenu :

```
PING 192.168.30.20 (192.168.30.20) 56(84) bytes of data.

--- 192.168.30.20 ping statistics ---
2 packets transmitted, 0 received, 100% packet loss, time 1034ms
```

```
nc: connect to 192.168.30.10 port 8080 (tcp) timed out: Operation in progress
```

```
nc: connect to 192.168.20.10 port 22 (tcp) timed out: Operation in progress
```
