#!/bin/bash
# openLI container configuration
sudo docker  exec provisioner ./provisioner-start.sh && \
#sudo docker  exec collector rabbitmqctl add_vhost "OpenLI-med" && \
#sudo docker  exec collector rabbitmqctl add_user "openli.nz" "security" && \
#sudo docker  exec collector rabbitmqctl set_permissions -p "OpenLI-med" "openli.nz" ".*" ".*" ".*" && \

sudo docker  exec collector ./collector-start.sh && \
#sudo docker  exec collector service rabbitmq-server restart && \
sudo docker  exec mediator ./mediator-start.sh && \
sudo docker  exec provisioner ./rest.sh  
