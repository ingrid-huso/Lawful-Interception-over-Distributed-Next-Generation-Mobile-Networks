#!/bin/bash

cd ../open5gs 

echo "Halting existing running containers..."

if [ "$( sudo docker ps -q -f name=upf )" ]; then
        sudo docker compose down
	#sudo docker compose stop
fi

if [ "$( sudo docker ps -q -f name=nr_ue_1 )" ] || [ "$( sudo docker ps -q -f name=nr_ue_2 )" ]; then
        sudo docker compose -f nr-ue.yaml down
fi

if [ "$( sudo docker ps -q -f name=nr_gnb_1)" ] || [ "$( sudo docker ps -q -f name=nr_gnb_2 )" ]; then
        sudo docker compose -f nr-gnb.yaml down
fi

echo "All done!"
echo "[OPEN5GS] Starting docker containers..."
set -a
source .env

## FOR EDGE########## creating edge network

sudo docker  network inspect openli-poi > /dev/null 2>&1 || \
        sudo docker  network create --driver bridge \
        -o "com.docker .network.bridge.enable_icc=true" \
        --subnet $OPENLI_NETWORK_EDGE \
        openli-poi
##################################

sudo docker compose up -d --force-recreate && \
sleep 5 && \
sudo docker compose -f nr-gnb.yaml up -d  && \
sleep 5 && \
sudo docker compose -f nr-ue.yaml up -d  && \
sleep 5

source .env
echo "[PULSEAUDIO] start PULSEAUDIO over TCP"

cd ausf
cd KeyEscrow
sudo docker cp kgc.py ausf:/mnt/ausf/KeyEscrow/

cd ../../

#ADDED 18-09-2025
cd ueransim
sudo docker cp KeyEscrow nr_ue_1:/UERANSIM/build/
sudo docker cp KeyEscrow nr_ue_2:/UERANSIM/build/

#cd ../

#cd ../openli-training-lab && ./setup.sh
#cd ../openli-training-lab && ./setup.sh
#ADDED 12-09-2025
#cd agency
#sudo docker cp KeyEscrow agency:/home/openli-testagency/
#cd ..
####

# cd .. && \
# sleep 2 && \
# cd ./pythKeyEscrow && \
# ./copy_key.sh && \
#cd netcat
#sudo docker cp netcat_send/.  nr_ue_1:/UERANSIM/build/
#sudo docker cp netcat_receive/. nr_ue_2:/UERANSIM/build/

# TEMPORARY OPERATIONS FOR SCRIPT COPY
#######
# cd ../openli-training-lab/agency && \
# docker cp LEA_script_files agency:/home/openli-testagency && \
#######

#cd ../script && \
#./configure_openli.sh && \

# temporary operation copy script to decrypt .txt files
#sudo docker cp ../openli-training-lab/agency/util/util_files/. agency:/home/openli-testagency/util/util_files

# copy script for decapsulating GTP and installing necessary libraries
#sudo docker cp ../openli-training-lab/gtp_dec.py collector:/home/openli-coll
#sudo docker exec -it collector apt update
#sudo docker exec -it collector apt install python3-pip -y 
#sudo docker exec -it collector pip install scapy

# temporary operation copy script for VoIP
sudo docker cp pjsip/.  nr_ue_1:/UERANSIM/build/ && \
sudo docker cp pjsip/.  nr_ue_2:/UERANSIM/build/ && \

###########################
#sudo docker cp netcat/.  nr_ue_1:/UERANSIM/build/ && \
#sudo docker cp netcat/.  nr_ue_2:/UERANSIM/build/ && \

#sudo docker exec -it nr_ue_1 apt install python3-pip -y 
#sudo docker exec -it nr_ue_1 python3 -m pip install scapy
#sudo docker exec -it nr_ue_2 apt install python3-pip -y 
#sudo docker exec -it nr_ue_2 python3 -m pip install scapy


sudo docker cp network_config.sh nr_ue_1:/UERANSIM/build/ && \
sudo docker cp network_config.sh nr_ue_2:/UERANSIM/build/ && \

sudo docker exec -it nr_ue_1 ./network_config.sh && \
sudo docker exec -it nr_ue_2 ./network_config.sh && \

sudo docker exec -it nr_ue_1 sh -c "export HOST_IP=$HOST_IP" && \
sudo docker exec -it nr_ue_2 sh -c "export HOST_IP=$HOST_IP" && \

sudo docker exec -it nr_ue_1 sh -c "export PULSE_SERVER=tcp:$HOST_IP:34567" && \
sudo docker exec -it nr_ue_2 sh -c "export PULSE_SERVER=tcp:$HOST_IP:34567"

#sudo docker exec -it agency sh -c "chmod +x /home/openli-testagency/util/pcaputil"
###########################################

echo "Complete environment configured."
