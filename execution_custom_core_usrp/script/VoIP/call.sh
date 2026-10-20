#!/bin/bash
## LINES COMMENTED IL 12-09-2025
#COLLECTOR_IP_OPEN5GS=172.23.0.2
#sudo docker exec nr_gnb_2 iptables -t mangle -A PREROUTING -i eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS
#sudo docker exec nr_gnb_2 iptables -t mangle -A POSTROUTING -o eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS

#################################################################################################################################
#container_ip_UESIMTUN0=$(sudo docker  exec nr_ue_1 ip -4 addr show uesimtun0 | grep -oP 'inet \K[\d.]+')
#container_ip_UESIMTUN1=$(sudo docker  exec nr_ue_1 ip -4 addr show uesimtun1 | grep -oP 'inet \K[\d.]+')

# Determine who is IMS and who is the Internet
#if [[ ${container_ip_UESIMTUN0:-} =~ ^10\.45\. ]]; then
#  ip_addr_ims=$container_ip_UESIMTUN0; dev_ims="uesimtun0"
#fi

#if [[ ${container_ip_UESIMTUN1:-} =~ ^10\.45\. ]]; then
#  ip_addr_ims=$container_ip_UESIMTUN1; dev_ims="uesimtun1"
#fi
#################################################################################################################################

#set -euo pipefail

#ip_wwan0=$(ip -4 -o addr show wwan0 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1 || true)
#ip_wwan1=$(ip -4 -o addr show wwan1 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1 || true)

#ip_sender=""
#dev_sender=""

#if [[ "${ip_wwan0:-}" =~ ^10\.4[56]\.0\.2$ ]]; then
#  ip_sender="$ip_wwan0"
#  dev_sender="wwan0"
#fi

#if [[ -z "$ip_sender" && "${ip_wwan1:-}" =~ ^10\.4[56]\.0\.2$ ]]; then
#  ip_sender="$ip_wwan1"
#  dev_sender="wwan1"
#fi

#if [[ -z "$ip_sender" ]]; then
#  echo "[ERROR] UE1: i can't find IP 10.45/10.46 with .2 on wwan0/wwan1"
#  echo "  wwan0=${ip_wwan0:-<none>}"
#  echo "  wwan1=${ip_wwan1:-<none>}"
#  exit 1
#fi

#echo "[UE1] found IP=$ip_sender on $dev_sender"
#########################################################################################################################################
# --- Detect wwan interface inside nr_ue_1 and get IPv4 ---
dev_sender=""

for cand in wwan0 wwan1; do
  if sudo docker exec nr_ue_1 ip link show "$cand" >/dev/null 2>&1; then
    dev_sender="$cand"
    break
  fi
done

if [[ -z "$dev_sender" ]]; then
  echo "[UE1] ERROR: No wwan interface found in nr_ue_1"
  sudo docker exec nr_ue_1 ip -o link
  exit 1
fi

ip_sender=$(sudo docker exec nr_ue_1 \
  ip -4 -o addr show dev "$dev_sender" | awk '{print $4}' | cut -d/ -f1)

if [[ -z "$ip_sender" ]]; then
  echo "[UE1] ERROR: $dev_sender exists but it doesn't have IPv4"
  sudo docker exec nr_ue_1 ip -4 addr show dev "$dev_sender"
  exit 1
fi

echo "[UE1] Sender IP=$ip_sender on $dev_sender"

###ADDED
#sudo docker exec nr_ue_1 sh -lc 'ip route del default dev enp3s0f0 || true' &&\
#sudo ip route get 172.22.0.16
#sudo docker exec nr_ue_1 sh -lc 'ip route replace 172.22.0.0/16 dev wwan1 src 10.45.0.2'


#sudo docker  exec -it nr_ue_1 ./nr-binder $container_ip python3 /UERANSIM/build/call_tls.py

#COMMENTED 28/01/26
#sudo docker  exec nr_ue_1 ./nr-binder $ip_addr_ims python3 /UERANSIM/build/call_tls.py
sudo docker  exec nr_ue_1 ./nr-binder $ip_sender python3 /UERANSIM/build/call_tls.py
#sudo docker exec -e BIND_IP=10.45.0.2 nr_ue_1 python3 /UERANSIM/build/call_tls.py
#sudo docker exec -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.2 nr_ue_1 python3 /UERANSIM/build/call_tls.py
#sudo docker exec -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.2 nr_ue_1 python3 /UERANSIM/build/call_tls.py
#sudo docker exec -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.2 -e SIP_SERVER=172.31.19.43 nr_ue_1 python3 /UERANSIM/build/call_tls.py
#sudo docker exec --user 1001 -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.2 nr_ue_1 python3 /UERANSIM/build/call_tls.py
