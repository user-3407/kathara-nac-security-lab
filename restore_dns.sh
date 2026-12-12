#!/usr/bin/env bash
set -e
DNS_CTR=$(docker ps -a --filter "name=dns" --format "{{.Names}}" | head -n 1)
[ -z "$DNS_CTR" ] && { echo "dns container not found"; exit 1; }

docker exec "$DNS_CTR" sh -c '
ip link set eth0 up
ip addr replace 10.11.10.53/24 dev eth0
ip route replace 10.11.0.0/16 via 10.11.10.1 dev eth0 2>/dev/null || true
mkdir -p /etc/dns/zones
'
if [ -d "$HOME/labs/ALL_Automated/dns-persist" ]; then
    docker cp "$HOME/labs/ALL_Automated/dns-persist/." "$DNS_CTR:/etc/dns/"
fi
docker exec -d "$DNS_CTR" sh -c '
pgrep -f "DnsServerApp.dll" >/dev/null 2>&1 || (cd /opt/technitium/dns && dotnet DnsServerApp.dll /etc/dns >>/var/log/technitium.log 2>&1)
'
sleep 4
echo "DNS container configured: $DNS_CTR"
