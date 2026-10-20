#!/bin/bash
local_port=$1
#sudo docker  exec nr_ue_2 ./receive_files.sh $local_port &&\
sudo docker  exec nr_ue_2 ./receive_files.sh $local_port &&\

sleep 2 &&\

sudo docker  exec collector pkill -2 tracesplit &&\

#sleep 1 &&\

#echo "decapsulating..." &&\
#sudo docker exec collector python3 gtp_dec.py POI_files.pcap POI_files_dec.pcap &&\
#sudo docker exec collector tracereplay POI_files_dec.pcap ring:eth2 &&\
#echo "done!"

sleep 2 &&\

sudo docker  exec agency  pkill -2 tracesplit &&\
sudo docker  exec upf  pkill -2 tracesplit &&\
sudo docker  exec mediator pkill -2 tracesplit &&\
# lines added for latency
#####
sudo docker exec nr_ue_1 pkill -2 tshark &&\
sudo docker exec nr_ue_2 pkill -2 tshark



