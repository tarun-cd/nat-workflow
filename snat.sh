#!/bin/bash
set -e
sysctl -w net.ipv4.ip_forward=1

# Flush existing rules
iptables -t nat -F
# Add NAT masquerade
iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE
# Allow established connections
iptables -A FORWARD -m state --state RELATED,ESTABLISHED -j ACCEPT
iptables -A FORWARD -i eth0 -o eth0 -j ACCEPT
iptables-save > /etc/iptables.rules
