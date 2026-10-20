#!/bin/bash
## LINES COMMENTED 12-09-2025 - EDGE
COLLECTOR_IP_OPEN5GS=172.23.0.2
sudo docker exec nr_gnb_2 iptables -t mangle -A PREROUTING -i eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS
sudo docker exec nr_gnb_2 iptables -t mangle -A POSTROUTING -o eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS

container_ip_UESIMTUN0=$(sudo docker  exec nr_ue_1 ip -4 addr show uesimtun0 | grep -oP 'inet \K[\d.]+')
container_ip_UESIMTUN1=$(sudo docker  exec nr_ue_1 ip -4 addr show uesimtun1 | grep -oP 'inet \K[\d.]+')

# Determine who is IMS and who is the Internet
if [[ ${container_ip_UESIMTUN0:-} =~ ^10\.45\. ]]; then
  ip_addr_ims=$container_ip_UESIMTUN0; dev_ims="uesimtun0"
fi

if [[ ${container_ip_UESIMTUN1:-} =~ ^10\.45\. ]]; then
  ip_addr_ims=$container_ip_UESIMTUN1; dev_ims="uesimtun1"
fi


#sudo docker  exec -it nr_ue_1 ./nr-binder $container_ip python3 /UERANSIM/build/call_tls.py
sudo docker  exec nr_ue_1 ./nr-binder $ip_addr_ims python3 /UERANSIM/build/call_tls.py
