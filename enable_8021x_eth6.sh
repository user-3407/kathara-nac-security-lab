#!/usr/bin/env bash
set -e
kathara exec switch -- sh -c 'dpkg -i /shared/pkg/*.deb'
kathara exec switch -- ovs-vsctl --if-exists del-port s1 eth6
kathara exec switch -- sh -c '
ip link show veth-nac >/dev/null 2>&1 || ip link add veth-nac type veth peer name nac-ovs
ip link set veth-nac up
ip link set nac-ovs up
ovs-vsctl --may-exist add-port s1 nac-ovs tag=40
ip link show br-nac >/dev/null 2>&1 || ip link add name br-nac type bridge
ip link set eth6 master br-nac
ip link set veth-nac master br-nac
ip link set br-nac up
mkdir -p /etc/hostapd
cat > /etc/hostapd/hostapd-eth6.conf <<CONF
interface=br-nac
driver=wired
logger_stdout=-1
logger_stdout_level=2
ieee8021x=1
eapol_version=2
use_pae_group_addr=1
own_ip_addr=10.11.50.3
nas_identifier=switch-s1
auth_server_addr=10.11.50.2
auth_server_port=1812
auth_server_shared_secret=CHANGE_ME_RADIUS_SECRET
CONF
pkill hostapd || true
hostapd -B /etc/hostapd/hostapd-eth6.conf'
kathara exec nacclient -- wpa_cli -i eth0 reauthenticate
sleep 3
kathara exec nacclient -- wpa_cli -i eth0 status | grep -E "wpa_state|Supplicant PAE state|suppPortStatus|EAP state"
