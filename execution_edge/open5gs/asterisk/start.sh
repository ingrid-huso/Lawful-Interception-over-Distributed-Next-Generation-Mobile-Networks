#!/bin/bash

# Start Asterisk service
/etc/init.d/asterisk start
ip route add $UE_IPV4_IMS via $UPF_IP dev eth0
#ip route add $UE_IPV4_INTERNET via $UPF_IP dev eth0

service asterisk stop
service asterisk start

# Keep the container running indefinitely
tail -f /dev/null
