#!/bin/bash

set -e
cd "$(dirname "$0")"

for service in \
  Admin/firewall \
  Admin/rsyslog \
  Services/dns \
  Services/web \
  Services/filebrowser \
  Users/client
do
  echo "==> $service"
  docker compose -f "../$service/docker-compose.yml" up -d
done

docker ps --format 'table {{.Names}}\t{{.Status}}'
