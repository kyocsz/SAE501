#!/bin/bash

cd "$(dirname "$0")"

for service in \
  Users/client \
  Services/filebrowser \
  Services/web \
  Services/dns \
  Admin/rsyslog \
  Admin/firewall
do
  echo "==> $service"
  docker compose -f "../$service/docker-compose.yml" down
done

docker ps --format 'table {{.Names}}\t{{.Status}}'
