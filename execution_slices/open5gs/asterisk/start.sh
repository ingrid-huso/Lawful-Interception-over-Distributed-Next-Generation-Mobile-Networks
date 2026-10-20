#!/bin/bash

# Start Asterisk service
/etc/init.d/asterisk start

ip route add $UE_IPV4_IMS via $UPF_IP dev eth0
ip route add $UE_IPV4_INTERNET via $UPF2_IP dev eth0


#IMS_SUBNET="${UE_IPV4_IMS:?UE_IPV4_IMS mancante}"            # es. 10.45.0.0/24
#INTERNET_SUBNET="${UE_IPV4_INTERNET:?UE_IPV4_INTERNET mancante}"  # es. 10.46.0.0/24

# Next-hop (UPF) dal .env
#UPF_IP="${UPF_IP:?UPF_IP mancante}"
#UPF2_IP="${UPF2_IP:?UPF2_IP mancante}"

# AGGIUNTE Rimuovi eventuali rotte /32 residue che potrebbero avere precedenza
#ip -4 route show | awk '/^10\.45\.0\.[0-9]+ /{print $1}' | xargs -r -n1 ip route del || true
#ip -4 route show | awk '/^10\.46\.0\.[0-9]+ /{print $1}' | xargs -r -n1 ip route del || true

# 2) Aggiungi/aggiorna le rotte di rete verso gli UPF
#ip route replace "$IMS_SUBNET" via "$UPF_IP" dev eth0
#ip route replace "$INTERNET_SUBNET" via "$UPF2_IP" dev eth0


service asterisk start

# Keep the container running indefinitely
tail -f /dev/null
