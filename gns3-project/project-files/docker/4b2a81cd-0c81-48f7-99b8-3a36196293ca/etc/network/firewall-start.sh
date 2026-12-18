#!/bin/sh
set -e

ip link show br0 >/dev/null 2>&1 || ip link add br0 type bridge
ip link set eth0 master br0
ip link set eth1 master br0
sysctl -w net.bridge.bridge-nf-call-iptables=1
iptables-restore < /gns3volumes/etc/network/firewall-rules.v4
ip link set eth0 up
ip link set eth1 up
ip link set br0 up
