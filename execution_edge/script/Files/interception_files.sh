#!/bin/bash

# start of interception
#sudo docker  exec upf tshark -i eth0 -w UPF.pcap &\
sudo docker  exec upf traceconvert eth0 pcapfile:UPF_files.pcap &\
sudo docker  exec collector traceconvert eth2 pcapfile:POI_files.pcap &\
sudo docker  exec mediator traceconvert eth2 pcapfile:MDF_files.pcap &\

sudo docker  exec agency tracesplit etsilive:172.20.0.3:41003 pcapfile:CC_agency_files.pcap &\
#sudo docker  exec agency tracesplit etsilive:172.20.0.3:41003 pcapfile:CC_agency_files.pcap

# addition for starting pcap captures UE1 and UE2
####
sudo docker exec nr_ue_1 tshark -i uesimtun0 -w UE1_files_tun0.pcap &\
sudo docker exec nr_ue_2 tshark -i uesimtun0 -w UE2_files_tun0.pcap &\
sudo docker exec nr_ue_1 tshark -i uesimtun1 -w UE1_files_tun1.pcap &\
sudo docker exec nr_ue_2 tshark -i uesimtun1 -w UE2_files_tun1.pcap &\

sudo docker exec nr_gnb_1 tshark -i eth0 -w gnb_1_files.pcap &\
sudo docker exec nr_gnb_2 tshark -i eth0 -w gnb_2_files.pcap 
#sudo docker exec nr_gnb_1 tshark -i eth1 -w gnb_1_files.pcap &\
#sudo docker exec nr_gnb_2 tshark -i eth1 -w gnb_2_files.pcap 
