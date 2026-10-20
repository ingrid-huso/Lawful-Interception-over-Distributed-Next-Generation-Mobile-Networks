#!/bin/bash

cd ../open5gs 

echo "Halting existing running containers..."

if [ "$( sudo docker ps -q -f name=upf )" ]; then
        #sudo docker compose down
	sudo docker compose stop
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
source .env
echo "[PULSEAUDIO] start PULSEAUDIO over TCP"
#pactl load-module module-native-protcol-tcp port=34567 auth-ip-acl=$TEST_NETWORK


cd ausf
cd KeyEscrow
sudo docker cp kgc.py ausf:/mnt/ausf/KeyEscrow/

cd ../../
## ADDED IN BUILD 12-09-2025
# Installing tshark on UE1 and UE2 for latency (to remove these lines you would need to put them in the dockerfiles and redo the build)
######
#sudo docker exec -it nr_ue_1 apt update && \
#sudo docker exec -it nr_ue_1 apt install tshark -y

#sudo docker exec -it nr_ue_2 apt update && \
#sudo docker exec -it nr_ue_2 apt install tshark -y
######

### ADDED IN BUILD 12-09-2025, HERE TO DEBUG
<< 'Comment'
cd asterisk
sudo docker cp pjsip.conf asterisk:/mnt/asterisk/
sudo docker cp extensions.conf asterisk:/mnt/asterisk/

cd ..
cd tka
sudo docker cp KeyEscrow tka:/home/ 

cd ..
sudo docker exec -it ausf apt update && sudo docker exec -it ausf apt install -y python3-pip
sudo docker exec -it ausf pip3 install pycryptodome && sudo docker exec -it ausf pip install tate_bilinear_pairing

cd ausf
cd KeyEscrow
sudo docker cp kgc.py ausf:/mnt/ausf/KeyEscrow/

cd ../..
cd ueransim
sudo docker cp pjsip/receive_tls.py nr_ue_1:/UERANSIM/build/
sudo docker cp pjsip/call_tls.py nr_ue_1:/UERANSIM/build/
sudo docker cp pjsip/receive_tls.py nr_ue_2:/UERANSIM/build/
sudo docker cp pjsip/call_tls.py nr_ue_2:/UERANSIM/build/
sudo docker exec -it nr_ue_1 chmod +x receive_tls.py && sudo docker exec -it nr_ue_1 chmod +x call_tls.py
sudo docker exec -it nr_ue_2 chmod +x receive_tls.py && sudo docker exec -it nr_ue_2 chmod +x call_tls.py

cd KeyEscrow
sudo docker cp kgc.py nr_ue_1:/UERANSIM/build/KeyEscrow/
sudo docker cp kgc.py nr_ue_2:/UERANSIM/build/KeyEscrow/
sudo docker cp mo.py nr_ue_1:/UERANSIM/build/KeyEscrow/
sudo docker cp mo.py nr_ue_2:/UERANSIM/build/KeyEscrow/

cd ../../
Comment

#ADDED 18-09-2025
cd ueransim
sudo docker cp KeyEscrow nr_ue_1:/UERANSIM/build/
sudo docker cp KeyEscrow nr_ue_2:/UERANSIM/build/

cd ../

#cd ../openli-training-lab && ./setup.sh
cd ../openli-training-lab && ./setup.sh
#ADDED 12-09-2025
cd agency
sudo docker cp KeyEscrow agency:/home/openli-testagency/
sudo docker cp util agency:/home/openli-testagency/ #AGGIUNTA PER PROVA 13/10
cd ..
####

# cd .. && \
# sleep 2 && \
# cd ./pythKeyEscrow && \
# ./copy_key.sh && \

# cd ../open5gs/ueransim/netcat && \
# docker cp netcat_send/.  nr_ue_1:/UERANSIM/build/ && \
# docker cp netcat_receive/. nr_ue_2:/UERANSIM/build/

# TEMPORARY OPERATIONS FOR SCRIPT COPY
#######
# cd ../openli-training-lab/agency && \
# docker cp LEA_script_files agency:/home/openli-testagency && \
#######

cd ../script && \
./configure_openli.sh && \

# temporary operation copy script to decrypt .txt files
sudo docker cp ../openli-training-lab/agency/util/util_files/. agency:/home/openli-testagency/util/util_files

# copy script for decapsulating GTP and installing necessary libraries
sudo docker cp ../openli-training-lab/gtp_dec.py collector:/home/openli-coll
sudo docker exec -it collector apt update
sudo docker exec -it collector apt install python3-pip -y 
sudo docker exec -it collector pip install scapy

# temporary operation copy script for VoIP
sudo docker cp ../open5gs/ueransim/pjsip/.  nr_ue_1:/UERANSIM/build/ && \
sudo docker cp ../open5gs/ueransim/pjsip/.  nr_ue_2:/UERANSIM/build/ && \

###########################

#sudo docker exec -it nr_ue_1 apt install python3-pip -y 
#sudo docker exec -it nr_ue_1 python3 -m pip install scapy
#sudo docker exec -it nr_ue_2 apt install python3-pip -y 
#sudo docker exec -it nr_ue_2 python3 -m pip install scapy


sudo docker cp ../open5gs/ueransim/network_config.sh nr_ue_1:/UERANSIM/build/ && \
sudo docker cp ../open5gs/ueransim/network_config.sh nr_ue_2:/UERANSIM/build/ && \

sudo docker exec -it nr_ue_1 ./network_config.sh && \
sudo docker exec -it nr_ue_2 ./network_config.sh && \

sudo docker exec -it nr_ue_1 sh -c "export HOST_IP=$HOST_IP" && \
sudo docker exec -it nr_ue_2 sh -c "export HOST_IP=$HOST_IP" && \

sudo docker exec -it nr_ue_1 sh -c "export PULSE_SERVER=tcp:$HOST_IP:34567" && \
sudo docker exec -it nr_ue_2 sh -c "export PULSE_SERVER=tcp:$HOST_IP:34567"

sudo docker exec -it agency sh -c "chmod +x /home/openli-testagency/util/pcaputil" 
###########################################


: << 'COMMENT'
echo "Select the Custom option for combined configuration"

# Mostra un menu con due opzioni
PS3="Select an option: "
options=("VoIP" "Files" "Custom")

select choice in "${options[@]}"; do
    case $choice in
	"VoIP")
	      echo "Ambiente completo configurato. Avviare gli script nel seguente ordine per intercettazione di files:
	      1) ./intercept_all.sh 1
	      2) ./IRI_all.sh 1
	      3) ./receive_all.sh 1
	      4) ./send_all.sh 1
	      5) ./decipher_all.sh 1 
	      o in maniera automatica con ./execution_voip.sh" 
	      break
              ;;
	"Files")
	      echo "Ambiente completo configurato. Avviare gli script nel seguente ordine per intercettazione di files:
	      1) ./intercept_all.sh 2
	      2) ./IRI_all.sh 2
	      3) ./receive_all.sh 2
	      4) ./send_all.sh 2
	      5) ./decipher_all.sh 2 
	      o in maniera automatica con ./execution_files.sh" 
	      break
              ;;
	"Exit")
             echo "Exiting..."
             break
             ;;
            *)
            echo "Invalid choice, try again"
            ;;
   esac
done

COMMENT
