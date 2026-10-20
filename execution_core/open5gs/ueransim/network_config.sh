#!/bin/bash

#ip_addr=$(ip addr show uesimtun0 | grep -o 'inet [0-9.]*' | awk '{print $2}') && \

set -euo pipefail

# Takes the IP addresses of the IMS and Internet interfaces
ip_uesimtun0=$(ip -4 addr show uesimtun0 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')
ip_uesimtun1=$(ip -4 addr show uesimtun1 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}')

ip_addr_ims=""
ip_addr_internet=""
dev_ims=""
dev_internet=""
table_ims=""
table_internet=""

# Function to obtain the routing table name associated with an interface
# In your rt_tables they are mapped as: "100 rt_uesimtun0", "101 rt_uesimtun1"
get_table_name() {
  # search for the exact table name (rt_uesimtunX)
  grep -E "[[:space:]]$1$" /etc/iproute2/rt_tables | awk '{print $2}'
}

# Determine who is IMS and who is Internet
if [[ ${ip_uesimtun0:-} =~ ^10\.45\. ]]; then
  ip_addr_ims=$ip_uesimtun0; dev_ims="uesimtun0"; table_ims=$(get_table_name "rt_uesimtun0")
elif [[ ${ip_uesimtun0:-} =~ ^10\.46\. ]]; then
  ip_addr_internet=$ip_uesimtun0; dev_internet="uesimtun0"; table_internet=$(get_table_name "rt_uesimtun0")
fi

if [[ ${ip_uesimtun1:-} =~ ^10\.45\. ]]; then
  ip_addr_ims=$ip_uesimtun1; dev_ims="uesimtun1"; table_ims=$(get_table_name "rt_uesimtun1")
elif [[ ${ip_uesimtun1:-} =~ ^10\.46\. ]]; then
  ip_addr_internet=$ip_uesimtun1; dev_internet="uesimtun1"; table_internet=$(get_table_name "rt_uesimtun1")
fi

# Force route to host for PulseAudio TCP
ip route add $HOST_IP dev eth0 && \
ip route del default && \
ip route add default via $ip_addr_ims && \
ip route add $ASTERISK_IP via $ip_addr_ims dev $dev_ims
#ip route add $HOST_IP via $ip_addr_ims dev $dev_ims
