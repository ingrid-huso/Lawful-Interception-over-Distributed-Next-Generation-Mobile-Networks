#!/bin/bash
echo "Preparing network environment for SIP/RTP call"
echo "[1/7] Retrieving UPF IP address..."
UPF_IP=$(sudo docker inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' upf) 
echo "UPF IP detected: $UPF_IP"
# Add (or replace) a route inside the Asterisk container to reach the UE subnet (10.45.0.0/24) via the UPF
echo "[2/7] Configuring route inside Asterisk towards UE subnet (10.45.0.0/24)..."
sudo docker exec asterisk sh -lc "ip route replace 10.45.0.0/24 via $UPF_IP dev eth0; ip -4 r" 
# Enable IP forwarding inside the UPF container
echo "[3/7] Enabling IP forwarding inside UPF..."
sudo docker exec upf sh -lc 'sysctl -w net.ipv4.ip_forward=1'
# Remove default routes via wwan interfaces from the host
echo "[4/7] Removing default routes via wwan interfaces from host (if present)..."
sudo ip route del default dev wwan0 2>/dev/null || true 
sudo ip route del default dev wwan1 2>/dev/null || true
# Move the wwan interfaces into UE containers 
echo "[5/7] Moving wwan interfaces into UE containers..."
sudo ./move_wwan_to_containers_call.sh
# Connectivity test
echo "[6/7] Testing connectivity UE -> Asterisk..."
sudo docker exec nr_ue_1 ping -c 2 -W 1 172.22.0.16 
sudo docker exec nr_ue_2 ping -c 2 -W 1 172.22.0.16 
echo "[6/7] Testing connectivity Asterisk -> UE..."
sudo docker exec asterisk sh -lc "apt-get update && apt-get install -y iputils-ping"
sudo docker exec asterisk ping -c 2 -W 1 10.45.0.2 
sudo docker exec asterisk ping -c 2 -W 1 10.45.0.3
# Allow forwarding between UE network (ogstun) and Docker network (eth0) inside UPF
echo "[7/7] Configuring UPF firewall rules for forwarding..."
sudo docker exec upf sh -lc ' iptables -C FORWARD -i ogstun -o eth0 -j ACCEPT 2>/dev/null || iptables -A FORWARD -i ogstun -o eth0 -j ACCEPT iptables -C FORWARD -i eth0 -o ogstun -j ACCEPT 2>/dev/null || iptables -A FORWARD -i eth0 -o ogstun -j ACCEPT ' 
# Ensure IP forwarding is enabled (redundant but safe)
echo "[7/7] Ensuring IP forwarding is enabled (safety check)..."
sudo docker exec upf sysctl -w net.ipv4.ip_forward=1 
# Enable NAT (MASQUERADE) in UPF for outbound traffic via eth0
echo "[7/7] Enabling NAT (MASQUERADE) on UPF for outbound traffic..."
sudo docker exec upf sh -lc ' iptables -t nat -C POSTROUTING -o eth0 -j MASQUERADE 2>/dev/null || iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE '
echo "Network preparation completed. Run the script in the following order for call interception:
1) ./intercept_all.sh
2) ./receive_all.sh
3) ./send_all.sh
4) ./decipher_all.sh "
