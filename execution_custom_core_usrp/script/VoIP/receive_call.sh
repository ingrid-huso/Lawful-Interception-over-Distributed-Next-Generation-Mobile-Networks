#!/bin/bash
#################################################################################################################################
#container_ip2_wwan0=$(sudo docker  exec nr_ue_2 ip -4 addr show wwan0 | grep -oP 'inet \K[\d.]+')
#container_ip2_wwan1=$(sudo docker  exec nr_ue_2 ip -4 addr show wwan1 | grep -oP 'inet \K[\d.]+')

# Determine who is IMS and who is Internet
#if [[ ${container_ip2_UESIMTUN0:-} =~ ^10\.45\. ]]; then
#  ip2_addr_ims=$container_ip2_UESIMTUN0; dev_ims="uesimtun0"
#fi

#if [[ ${container_ip2_UESIMTUN1:-} =~ ^10\.45\. ]]; then
#  ip2_addr_ims=$container_ip2_UESIMTUN1; dev_ims="uesimtun1"
#fi
#################################################################################################################################

#set -euo pipefail

# Read IP on wwan0 and wwan1 (if not exist, empty string)
#ip_wwan0=$(ip -4 -o addr show wwan0 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1 || true)
#ip_wwan1=$(ip -4 -o addr show wwan1 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1 || true)

#ip_receiver=""
#dev_receiver=""

# UE2 must be ...0.3 on both 10.45 and 10.46
#if [[ "${ip_wwan0:-}" =~ ^10\.4[56]\.0\.3$ ]]; then
#  ip_receiver="$ip_wwan0"
#  dev_receiver="wwan0"
#fi

#if [[ -z "$ip_receiver" && "${ip_wwan1:-}" =~ ^10\.4[56]\.0\.3$ ]]; then
#  ip_receiver="$ip_wwan1"
#  dev_receiver="wwan1"
#fi

#if [[ -z "$ip_receiver" ]]; then
#  echo "[ERROR] UE2: i can't find IP 10.45/10.46 with .3 on wwan0/wwan1"
#  echo "  wwan0=${ip_wwan0:-<none>}"
#  echo "  wwan1=${ip_wwan1:-<none>}"
#  exit 1
#fi

#echo "[UE2] found IP=$ip_receiver on $dev_receiver"
####################################################################################################################################

# --- Detect wwan interface inside nr_ue_2 and get IPv4 ---
dev_receiver=""

for cand in wwan0 wwan1; do
  if sudo docker exec nr_ue_2 ip link show "$cand" >/dev/null 2>&1; then
    dev_receiver="$cand"
    break
  fi
done

if [[ -z "$dev_receiver" ]]; then
  echo "[UE2] ERROR: No wwan interface found in nr_ue_2"
  sudo docker exec nr_ue_2 ip -o link
  exit 1
fi

ip_receiver=$(sudo docker exec nr_ue_2 \
  ip -4 -o addr show dev "$dev_receiver" | awk '{print $4}' | cut -d/ -f1)

if [[ -z "$ip_receiver" ]]; then
  echo "[UE2] ERROR: $dev_receiver exists but it doesn't have IPv4"
  sudo docker exec nr_ue_2 ip -4 addr show dev "$dev_receiver"
  exit 1
fi

echo "[UE2] Receiver IP=$ip_receiver on $dev_receiver"

###ADDED
#sudo ip route del default dev enp3s0f0 2>/dev/null || true && \
#sudo ip route get 172.22.0.16
#sudo docker exec nr_ue_2 sh -lc 'ip route replace 172.22.0.0/16 dev wwan0 src 10.45.0.3'
#sudo docker  exec -it nr_ue_2 ./nr-binder $container_ip_2 python3 /UERANSIM/build/receive_tls.py call.wav &&\

#COMMENTED 28/01/26
#sudo docker exec nr_ue_2 ./nr-binder $ip2_addr_ims python3 /UERANSIM/build/receive_tls.py call.wav &&\
sudo docker exec nr_ue_2 ./nr-binder $ip_receiver python3 /UERANSIM/build/receive_tls.py 60sec.wav &&\
#sudo docker exec -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.3 nr_ue_2 python3 /UERANSIM/build/receive_tls.py 15sec.wav && \
#sudo docker exec -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.3 -e SIP_SERVER=172.31.19.43 nr_ue_2 python3 /UERANSIM/build/receive_tls.py 15sec.wav && \
#sudo docker exec --user 1002 -e HOST_IP=172.22.0.1 -e BIND_IP=10.45.0.3 nr_ue_2 python3 /UERANSIM/build/receive_tls.py 15sec.wav &&

sudo docker exec collector pkill -2 tracesplit &&\

#sleep 1 &&\
#echo "decapsuling..." &&\
#sudo docker exec collector python3 gtp_dec.py POI.pcap POI_dec.pcap &&\
#echo "done" &&\
#sudo docker exec collector tracereplay POI_dec.pcap ring:eth2 &&\


sudo docker exec agency  pkill -2 tracesplit &&\
sudo docker exec upf  pkill -2 tracesplit &&\
sudo docker exec mediator pkill -2 tracesplit &&\

# lines added for latency
#####
sudo docker exec nr_ue_1 pkill -2 tshark &&\
sudo docker exec nr_ue_2 pkill -2 tshark 

## LINES COMMENTED ON 12-09-25
# Eliminate routing rules to allow multiple consecutive runs without having to rerun start_all.sh
#COLLECTOR_IP_OPEN5GS=172.23.0.2
#sudo docker exec nr_gnb_2 iptables -t mangle -D PREROUTING -i eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS
#sudo docker exec nr_gnb_2 iptables -t mangle -D POSTROUTING -o eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS
