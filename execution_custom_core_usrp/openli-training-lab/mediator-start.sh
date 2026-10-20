#!/bin/bash
#
pkill -u rabbitmq
rm -rf /var/run/rabbitmq/*
rm -rf /var/lib/rabbitmq/mnesia/*
service rabbitmq-server stop
service rabbitmq-server start
rabbitmqctl add_vhost "OpenLI-med" && \
rabbitmqctl add_user "openli.nz" "security" && \
rabbitmqctl set_permissions -p "OpenLI-med" "openli.nz" ".*" ".*" ".*" && \
cp /etc/openli/rsyslog.d/10-openli-mediator.conf /etc/rsyslog.d/ && \
service rsyslog restart && \
sleep 2 && \
service openli-mediator restart && \
bash
