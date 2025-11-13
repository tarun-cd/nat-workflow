#!/bin/bash
ENI_ID="__ENI_ID__"
set -e

# Enable IP forwarding
sysctl -w net.ipv4.ip_forward=1

# Apply SNAT rules
/opt/nat/snat.sh
logger "NAT instance ${ENI_ID} configured for IP forwarding."
