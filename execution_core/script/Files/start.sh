#!/bin/bash

cd ../open5gs 

echo "Halting existing running containers..."

if [ "$( sudo docker ps -q -f name=upf )" ]; then
        sudo docker compose down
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
#HOST_IP="$(ip -4 -o a | awk '{print $4}' | cut -d/ -f1 | grep -v 127.0.0.1 | head -n1)"

sudo docker compose up -d && \
sleep 5 && \
sudo docker compose -f nr-gnb.yaml up -d  && \
sleep 5 && \
sudo docker compose -f nr-ue.yaml up -d  && \
source .env
echo "[PULSEAUDIO] start PULSEAUDIO over TCP"
#pactl load-module module-native-protcol-tcp port=34567 auth-ip-acl=$TEST_NETWORK

cd ../openli-training-lab && ./setup.sh

cd .. && \
sleep 2 && \
cd ./pythKeyEscrow && \
./copy_key.sh && \

cd ../open5gs/ueransim/netcat && \
docker cp netcat_send/.  nr_ue_1:/UERANSIM/build && \
docker cp netcat_receive/. nr_ue_2:/UERANSIM/build

# TEMPORARY OPERATIONS FOR SCRIPT COPY
#######
#cd ../../../openli-training-lab/agency && \
#docker cp util/util_files/. agency:/home/openli-testagency/util/util_files && \
#######
cd ..
cd ..
cd ../script && \
./configure_openli.sh && \

echo "VoIP environment configured. Run the scripts in the following order to initiate the call:
1) interception.sh 
2) IRI.sh
3) receive_call.sh 
4) call.sh

Once the call is finished, stop the interception.sh script and start: decipher.sh"

echo "File transfer environment configured. Run the scripts in the following order to intercept files:
1) interception_files.sh
2) IRI.sh
3) img_UE2.sh 1234
4) img_UE1.sh 1234
5) decoding..."
