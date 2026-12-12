#!/bin/sh

mkdir -p /var/www/cgi-bin/luci/admin/network /var/lib/misc /var/run /tmp /tmp/log /var/log
if [ -f /shared/luci-dns-cgi ]; then
cp /shared/luci-dns-cgi /var/www/cgi-bin/luci/admin/network/dns
chmod +x /var/www/cgi-bin/luci/admin/network/dns
fi
[ -f /shared/luci_dns.hosts ] && cp /shared/luci_dns.hosts /tmp/luci_dns.hosts 2>/dev/null || true
grep -q "orzuyev" /tmp/luci_dns.hosts 2>/dev/null || echo "10.11.10.2 orzuyev" >> /tmp/luci_dns.hosts
cp /tmp/luci_dns.hosts /shared/luci_dns.hosts 2>/dev/null || true

pkill -9 -x dnsmasq 2>/dev/null || true
rm -f /var/run/dnsmasq.pid /tmp/dnsmasq.err
touch /tmp/luci_dns.hosts /var/lib/misc/dnsmasq.leases /tmp/dnsmasq.err
chown -R nobody:nogroup /var/lib/misc
chmod 755 /var/lib/misc && chmod 666 /tmp/luci_dns.hosts /tmp/dnsmasq.err && chmod 644 /var/lib/misc/dnsmasq.leases

/usr/sbin/dnsmasq --bind-interfaces --except-interface=lo \
--interface=eth0.10 --interface=eth0.20 --interface=eth0.30 --interface=eth0.40 \
--listen-address=10.11.10.1 --listen-address=10.11.20.1 --listen-address=10.11.30.1 --listen-address=10.11.40.1 \
--dhcp-range=eth0.10,10.11.10.100,10.11.10.200,12h \
--dhcp-range=eth0.20,10.11.20.100,10.11.20.200,12h \
--dhcp-range=eth0.30,10.11.30.100,10.11.30.200,12h \
--dhcp-range=eth0.40,10.11.40.100,10.11.40.200,12h \
--dhcp-option=eth0.10,option:router,10.11.10.1 \
--dhcp-option=eth0.20,option:router,10.11.20.1 \
--dhcp-option=eth0.30,option:router,10.11.30.1 \
--dhcp-option=eth0.40,option:router,10.11.40.1 \
--dhcp-option=option:dns-server,8.8.8.8,1.1.1.1 \
--addn-hosts=/tmp/luci_dns.hosts \
--dhcp-leasefile=/var/lib/misc/dnsmasq.leases \
--pid-file=/var/run/dnsmasq.pid 2>/tmp/dnsmasq.err || true

pkill -f "http.server.*80" 2>/dev/null || true
cd /var/www && nohup python3 -m http.server --cgi 80 >/tmp/http80.log 2>&1 &
