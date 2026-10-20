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
sudo docker  cp collector:/home/openli-coll/POI_files_dec.pcap ./pcap_files/"$giorno_mese"/POI_files_dec.pcap
sudo docker  cp mediator:/home/openli-med/MDF_files.pcap ./pcap_files/"$giorno_mese"/MDF_files.pcap
sudo docker  cp upf:/open5gs/UPF_files.pcap ./pcap_files/"$giorno_mese"/UPF_files.pcap

# lines added for latency
#####
sudo docker cp nr_ue_1:/UERANSIM/build/UE1_files_tun0.pcap ./pcap_files/"$giorno_mese"/UE1_files_tun0.pcap
sudo docker cp nr_ue_1:/UERANSIM/build/UE1_files_tun1.pcap ./pcap_files/"$giorno_mese"/UE1_files_tun1.pcap
sudo docker cp nr_ue_2:/UERANSIM/build/UE2_files_tun0.pcap ./pcap_files/"$giorno_mese"/UE2_files_tun0.pcap
sudo docker cp nr_ue_2:/UERANSIM/build/UE2_files_tun1.pcap ./pcap_files/"$giorno_mese"/UE2_files_tun1.pcap
#####

###############################################################
sudo docker cp nr_gnb_1:/UERANSIM/build/gnb_1_files.pcap ./pcap_files/"$giorno_mese"/gnb_1_files.pcap
sudo docker cp nr_gnb_2:/UERANSIM/build/gnb_2_files.pcap ./pcap_files/"$giorno_mese"/gnb_2_files.pcap
###############################################################

sudo docker  exec agency rm /home/openli-testagency/CC_agency_files.pcap

sudo docker  exec collector rm /home/openli-coll/POI_files.pcap
sudo docker  exec collector rm /home/openli-coll/POI_files_dec.pcap
sudo docker  exec mediator rm /home/openli-med/MDF_files.pcap
sudo docker  exec upf rm /open5gs/UPF_files.pcap

sudo docker  exec agency rm /home/openli-testagency/util/util_files/reassembled_files/reassembled_file.txt

sudo docker exec nr_ue_1 rm /UERANSIM/build/UE1_files_tun0.pcap
sudo docker exec nr_ue_1 rm /UERANSIM/build/UE1_files_tun1.pcap
sudo docker exec nr_ue_2 rm /UERANSIM/build/UE2_files_tun0.pcap
sudo docker exec nr_ue_2 rm /UERANSIM/build/UE2_files_tun1.pcap

###############################################################
sudo docker exec nr_gnb_1 rm /UERANSIM/build/gnb_1_files.pcap
sudo docker exec nr_gnb_2 rm /UERANSIM/build/gnb_2_files.pcap
###############################################################

### UNCOMMENT TO SEND IMAGE and COMMENT NEXT LINE
# sudo docker  exec -it agency rm /home/openli-testagency/deciphered_file.jpg
sudo docker  exec agency rm /home/openli-testagency/deciphered_file.txt

sudo chmod +r ./pcap_files/"$giorno_mese"/*.pcap

