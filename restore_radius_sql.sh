#!/usr/bin/env bash
set -euo pipefail

DEB_DIR="/home/orzuyev/labs/ALL_Automated/radius/debs"
CID=$(docker ps --filter "name=radius" --format "{{.ID}}" | head -n 1)

if [ -z "$CID" ]; then
echo "radius container not running" >&2
exit 1
fi

docker exec "$CID" mkdir -p /tmp/debs
docker cp "$DEB_DIR"/mariadb-common_*.deb "$CID":/tmp/debs/mariadb-common.deb
docker cp "$DEB_DIR"/libmariadb3_*.deb "$CID":/tmp/debs/libmariadb3.deb
docker cp "$DEB_DIR"/freeradius-mysql_*.deb "$CID":/tmp/debs/freeradius-mysql.deb
docker exec "$CID" dpkg -i --force-depends \
/tmp/debs/mariadb-common.deb \
/tmp/debs/libmariadb3.deb \
/tmp/debs/freeradius-mysql.deb
docker exec "$CID" freeradius -XC >/dev/null
docker exec "$CID" /etc/init.d/freeradius restart
