#!/bin/bash
set -e

NET_NAME=$(docker inspect radius-mysql --format '{{range $k, $v := .NetworkSettings.Networks}}{{$k}}{{end}}')
RADIUS_CTR=$(docker ps --filter "name=kathara_.*_radius_" --format "{{.Names}}" | head -n 1)

if [ -n "$NET_NAME" ] && [ -n "$RADIUS_CTR" ]; then
docker network connect "$NET_NAME" "$RADIUS_CTR" 2>/dev/null || true
fi

kathara exec radius -- /bin/sh -c '
kathara exec radius -- ip route replace 10.11.0.0/16 via 10.11.50.1 dev eth0 2>/dev/null || true
sed -i -E "s|^([[:space:]]*server[[:space:]]*=).*|\1 \"172.19.0.4\"|; s|^([[:space:]]*port[[:space:]]*=).*|\1 3306|; s|^([[:space:]]*login[[:space:]]*=).*|\1 \"radius\"|; s|^([[:space:]]*password[[:space:]]*=).*|\1 \"radiuspass123\"|; s/^[[:space:]]*(certificate_file|private_key_file|ca_file|ca_path)[[:space:]]*=/#&/" /etc/freeradius/3.0/mods-available/sql
pkill -9 freeradius 2>/dev/null || true
freeradius -XC >/dev/null
setsid /usr/sbin/freeradius -f >/tmp/freeradius-nac.log 2>&1 </dev/null &
sleep 2
ps aux | grep freeradius | grep -v grep
ss -lunp | grep 1812 || true
tail -n 20 /tmp/freeradius-nac.log
'
