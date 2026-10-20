#!/bin/bash

sudo docker exec agency ./util/util_files/decrypt_LEA_files.sh

giorno_mese=$(date +"%d-%m_%H-%M")
cd ..
mkdir pcap_files
cd pcap_files
mkdir "$giorno_mese"                 
cd ..

sudo docker  cp agency:/home/openli-testagency/CC_agency_files.pcap ./pcap_files/"$giorno_mese"/CC_agency_files.pcap

### UNCOMMENT TO SEND IMAGE and COMMENT NEXT LINE
# sudo docker  cp agency:/home/openli-testagency/deciphered_file.jpg ./pcap_files/"$giorno_mese"/deciphered_file.jpg
sudo docker  cp agency:/home/openli-testagency/deciphered_file.txt ./pcap_files/"$giorno_mese"/deciphered_file.txt

sudo docker  cp agency:/home/openli-testagency/util/util_files/reassembled_files/reassembled_file.txt ./pcap_files/"$giorno_mese"/reassembled_file.txt

sudo docker  cp collector:/home/openli-coll/POI_files.pcap ./pcap_files/"$giorno_mese"/POI_files.pcap
#sudo docker  cp collector:/home/openli-coll/POI_files_dec.pcap ./pcap_files/"$giorno_mese"/POI_files_dec.pcap
sudo docker  cp mediator:/home/openli-med/MDF_files.pcap ./pcap_files/"$giorno_mese"/MDF_files.pcap
sudo docker  cp upf:/open5gs/UPF_files.pcap ./pcap_files/"$giorno_mese"/UPF_files.pcap

# lines added for latency
#####
ue1_if=$(sudo docker exec nr_ue_1 sh -lc 'for i in wwan0 wwan1; do ip link show $i >/dev/null 2>&1 && echo $i && exit; done; exit 1')
ue2_if=$(sudo docker exec nr_ue_2 sh -lc 'for i in wwan0 wwan1; do ip link show $i >/dev/null 2>&1 && echo $i && exit; done; exit 1')

sudo docker cp nr_ue_1:/UERANSIM/build/"UE1_${ue1_if}_files.pcap" ./pcap_files/"$giorno_mese"/"UE1_${ue1_if}_files.pcap" && \
sudo docker cp nr_ue_2:/UERANSIM/build/"UE2_${ue2_if}_files.pcap" ./pcap_files/"$giorno_mese"/"UE2_${ue2_if}_files.pcap" && \

#####

: << 'COMMENT'
sudo docker  exec agency rm /home/openli-testagency/CC_agency_files.pcap

sudo docker  exec collector rm /home/openli-coll/POI_files.pcap
#sudo docker  exec collector rm /home/openli-coll/POI_files_dec.pcap
sudo docker  exec mediator rm /home/openli-med/MDF_files.pcap
sudo docker  exec upf rm /open5gs/UPF_files.pcap

sudo docker  exec agency rm /home/openli-testagency/util/util_files/reassembled_files/reassembled_file.txt

sudo docker exec nr_ue_1 rm /UERANSIM/build/UE1_tun0_files.pcap
sudo docker exec nr_ue_2 rm /UERANSIM/build/UE2_tun0_files.pcap

sudo docker exec nr_ue_1 rm /UERANSIM/build/UE1_tun1_files.pcap
sudo docker exec nr_ue_2 rm /UERANSIM/build/UE2_tun1_files.pcap


### UNCOMMENT TO SEND IMAGE and COMMENT ON NEXT LINE
# sudo docker  exec -it agency rm /home/openli-testagency/deciphered_file.jpg
sudo docker  exec agency rm /home/openli-testagency/deciphered_file.txt

COMMENT

sudo chmod 777 ./pcap_files/"$giorno_mese"/*

