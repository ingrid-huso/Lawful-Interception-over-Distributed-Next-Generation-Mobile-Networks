#!/bin/bash

container_ip_UESIMTUN0=$(sudo docker  exec nr_ue_1 ip -4 addr show uesimtun0 | grep -oP 'inet \K[\d.]+')
container_ip_UESIMTUN1=$(sudo docker  exec nr_ue_1 ip -4 addr show uesimtun1 | grep -oP 'inet \K[\d.]+')

# Determine who is IMS and who is the Internet
if [[ ${container_ip_UESIMTUN0:-} =~ ^10\.45\. ]]; then
  ip_addr_ims=$container_ip_UESIMTUN0; dev_ims="uesimtun0"
fi

if [[ ${container_ip_UESIMTUN1:-} =~ ^10\.45\. ]]; then
  ip_addr_ims=$container_ip_UESIMTUN1; dev_ims="uesimtun1"
fi

local_port=$1
#sudo docker  exec -it nr_ue_2 ./nr-binder $container_ip python3 /UERANSIM/build/receive_tls.py 30sec.wav &&\

sudo docker  exec nr_ue_2 ./receive_files.sh $local_port &&\
#sudo docker  exec nr_ue_2 ./receive_files_ftp.sh $local_port &&\

sleep 2 &&\

sudo docker  exec collector pkill -2 tracesplit &&\

#sleep 1 &&\

#########################################################################################
#echo "decapsulating..." &&\
#sudo docker exec collector python3 gtp_dec.py POI_files.pcap POI_files_dec.pcap &&\
#sudo docker exec collector tracereplay POI_files_dec.pcap ring:eth3 &&\
#echo "done!"
#########################################################################################

sleep 2 &&\

sudo docker  exec agency  pkill -2 tracesplit &&\
#sudo docker  exec upf  pkill -2 tracesplit &&\
sudo docker  exec upf2  pkill -2 tracesplit &&\
sudo docker  exec mediator pkill -2 tracesplit &&\
# lines added for latency
#####
sudo docker exec nr_ue_1 pkill -2 tshark &&\
sudo docker exec nr_ue_2 pkill -2 tshark

## LINES COMMENTED ON 12-09-25
# Eliminate routing rules to allow multiple consecutive runs without having to rerun start_all.sh
#COLLECTOR_IP_OPEN5GS=172.23.0.2
#sudo docker exec nr_gnb_2 iptables -t mangle -D PREROUTING -i eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS
#sudo docker exec nr_gnb_2 iptables -t mangle -D POSTROUTING -o eth0 -j TEE --gateway $COLLECTOR_IP_OPEN5GS
