#!/usr/bin/env bash
set -e

echo "=== 1. NACCLIENT 802.1X / EAP AUTHORIZATION STATUS ==="
kathara exec nacclient -- wpa_cli -i eth0 status | grep -E "wpa_state|Supplicant PAE state|suppPortStatus|EAP state|address|Selected interface" || \
kathara exec nacclient -- wpa_cli -i eth0 status

echo ""
echo "=== 2. NACCLIENT SUPPLICANT CONFIG (PEAP / MSCHAPv2) ==="
kathara exec nacclient -- cat /etc/wpa_supplicant/wpa_supplicant-eth0.conf

echo ""
echo "=== 3. SWITCH AUTHENTICATOR (hostapd) & BRIDGE / OVS STATE ==="
kathara exec switch -- pgrep -a hostapd
kathara exec switch -- ovs-vsctl show
kathara exec switch -- ip -br link show br-nac eth6 veth-nac veth-s1 2>/dev/null || true

echo ""
echo "=== 4. NACCLIENT IP, ROUTING, DNS & FREERADIUS AUTH ==="
kathara exec nacclient -- ip -br addr
kathara exec nacclient -- ip route
kathara exec nacclient -- ping -c 2 -W 2 orzuyev || true
kathara exec nacclient -- radtest CHANGE_ME_USER CHANGE_ME_PASSWORD 10.11.50.2 0 CHANGE_ME_RADIUS_SECRET
