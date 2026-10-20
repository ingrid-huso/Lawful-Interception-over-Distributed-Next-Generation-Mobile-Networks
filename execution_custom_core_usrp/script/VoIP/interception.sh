#!/bin/bash

# start of interception
#sudo docker  exec upf tshark -i eth0 -w UPF.pcap &\
sudo docker  exec upf traceconvert eth0 pcapfile:UPF.pcap &\
sudo docker  exec upf traceconvert ogstun pcapfile:UPF2.pcap &\
sudo docker  exec collector traceconvert eth2 pcapfile:POI.pcap &\
sudo docker  exec mediator traceconvert eth2 pcapfile:MDF.pcap &\
#sudo docker  exec -it agency tracesplit etsilive:172.20.0.3:41003 pcapfile:CC_agency.pcap
sudo docker  exec agency tracesplit etsilive:172.20.0.3:41003 pcapfile:CC_agency.pcap &\

# addition for starting pcap captures UE1 and UE2
####
#sudo docker exec nr_ue_1 tshark -i wwan0 -w UE1_wwan0.pcap &\
#sudo docker exec nr_ue_2 tshark -i wwan0 -w UE2_wwan0.pcap &\
#sudo docker exec nr_ue_1 tshark -i wwan1 -w UE1_wwan1.pcap &\
#sudo docker exec nr_ue_2 tshark -i wwan1 -w UE2_wwan1.pcap
###
#sudo docker exec nr_ue_1 tshark -i br-aa33e86b8d5d -w HOST_docker_5061.pcap &\
#sudo docker exec nr_ue_2 tshark -i br-aa33e86b8d5d -w HOST_docker2_5061.pcap 


ue1_if=$(sudo docker exec nr_ue_1 sh -lc 'for i in wwan0 wwan1; do ip link show $i >/dev/null 2>&1 && echo $i && exit; done; exit 1')
ue2_if=$(sudo docker exec nr_ue_2 sh -lc 'for i in wwan0 wwan1; do ip link show $i >/dev/null 2>&1 && echo $i && exit; done; exit 1')

echo "[UE1] capturing on $ue1_if"
echo "[UE2] capturing on $ue2_if"

sudo docker exec nr_ue_1 tshark -i "$ue1_if" -w "UE1_${ue1_if}.pcap" &\
sudo docker exec nr_ue_2 tshark -i "$ue2_if" -w "UE2_${ue2_if}.pcap"

