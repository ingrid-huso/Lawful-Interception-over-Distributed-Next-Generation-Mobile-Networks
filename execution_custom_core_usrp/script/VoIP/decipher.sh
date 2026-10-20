#!/bin/bash

#sudo docker  exec -it agency ./util/decrypt.sh

#sudo docker exec agency sh -c "chmod +x /home/openli-testagency/util/decrypt.sh"
#sudo docker exec agency sh -c "chmod +x /home/openli-testagency/util/pcaputil" 

sudo docker exec -t agency ./util/decrypt.sh

giorno_mese=$(date +"%d-%m_%H-%M")
cd ..
mkdir pcap
cd pcap
mkdir "$giorno_mese"                 
cd ..

sudo docker  cp agency:/home/openli-testagency/CC_agency.pcap ./pcap/"$giorno_mese"/CC_agency.pcap
sudo docker  cp agency:/home/openli-testagency/CC_decipher.wav ./pcap/"$giorno_mese"/CC_decipher.wav
#sudo docker  cp agency:/home/openli-testagency/CC_cipher.wav ./pcap/"$giorno_mese"/CC_cipher.wav #(commentato perché enorme da copiare)
#sudo docker  cp agency:/home/openli-testagency/CC_decipher.txt ./pcap/"$giorno_mese"/CC_decipher.txt

sudo docker  cp collector:/home/openli-coll/POI.pcap ./pcap/"$giorno_mese"/POI.pcap
#sudo docker  cp collector:/home/openli-coll/POI_dec.pcap ./pcap/"$giorno_mese"/POI_dec.pcap
sudo docker  cp mediator:/home/openli-med/MDF.pcap ./pcap/"$giorno_mese"/MDF.pcap
sudo docker  cp upf:/open5gs/UPF.pcap ./pcap/"$giorno_mese"/UPF.pcap

ue1_if=$(sudo docker exec nr_ue_1 sh -lc 'for i in wwan0 wwan1; do ip link show $i >/dev/null 2>&1 && echo $i && exit; done; exit 1')
ue2_if=$(sudo docker exec nr_ue_2 sh -lc 'for i in wwan0 wwan1; do ip link show $i >/dev/null 2>&1 && echo $i && exit; done; exit 1')

sudo docker cp nr_ue_1:/UERANSIM/build/"UE1_${ue1_if}.pcap" ./pcap/"$giorno_mese"/"UE1_${ue1_if}.pcap" && \
sudo docker cp nr_ue_2:/UERANSIM/build/"UE2_${ue2_if}.pcap" ./pcap/"$giorno_mese"/"UE2_${ue2_if}.pcap" && \

###
#sudo docker cp nr_ue_1:/UERANSIM/build/UE1_wwan0.pcap ./pcap/"$giorno_mese"/UE1_wwan0.pcap && \
#sudo docker cp nr_ue_2:/UERANSIM/build/UE2_wwan0.pcap ./pcap/"$giorno_mese"/UE2_wwan0.pcap && \

#sudo docker cp nr_ue_1:/UERANSIM/build/UE1_wwan1.pcap ./pcap/"$giorno_mese"/UE1_wwan1.pcap && \
#sudo docker cp nr_ue_2:/UERANSIM/build/UE2_wwan1.pcap ./pcap/"$giorno_mese"/UE2_wwan1.pcap && \
###

#sudo docker cp nr_ue_1:/UERANSIM/build/HOST_docker_5061.pcap ./pcap/"$giorno_mese"/HOST_docker_5061.pcap && \
#sudo docker cp nr_ue_2:/UERANSIM/build/HOST_docker2_5061.pcap ./pcap/"$giorno_mese"/HOST_docker2_5061.pcap && \


#sudo docker  exec -it agency rm /home/openli-testagency/CC_agency.pcap
#sudo docker  exec -it agency rm /home/openli-testagency/CC_decipher.wav
#sudo docker  exec -it agency rm /home/openli-testagency/CC_decipher.txt
#sudo docker  exec -it agency rm /home/openli-testagency/CC_cipher.wav

#sudo docker  exec -it collector rm /home/openli-coll/POI.pcap
#sudo docker  exec -it mediator rm /home/openli-med/MDF.pcap
#sudo docker  exec -it upf rm /open5gs/UPF.pcap

#sudo docker  exec agency rm /home/openli-testagency/CC_agency.pcap
#sudo docker  exec agency rm /home/openli-testagency/CC_decipher.wav
#sudo docker  exec agency rm /home/openli-testagency/CC_decipher.txt
#sudo docker  exec agency rm /home/openli-testagency/CC_cipher.wav

#sudo docker exec nr_ue_1 rm /UERANSIM/build/UE1.pcap
#sudo docker exec nr_ue_2 rm /UERANSIM/build/UE2.pcap

#sudo docker  exec collector rm /home/openli-coll/POI.pcap
#sudo docker  exec collector rm /home/openli-coll/POI_dec.pcap
#sudo docker  exec mediator rm /home/openli-med/MDF.pcap
#sudo docker  exec upf rm /open5gs/UPF.pcap

sudo chmod 777 ./pcap/"$giorno_mese"/*
