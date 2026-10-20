FROM ubuntu:focal
ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /home/openli-prov

RUN apt-get -y update && apt-get -y install \
            apt-transport-https \
            curl \
            gnupg \
            lsb-release \
            git
           
RUN apt-get update && apt-get install -y \
    git build-essential autoconf automake libtool pkg-config

RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libwandio/cfg/setup/bash.deb.sh' | bash
RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libwandder/cfg/setup/bash.deb.sh' | bash
RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libtrace/cfg/setup/bash.deb.sh' | bash
RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/openli/cfg/setup/bash.deb.sh' | bash

RUN apt-get update && apt-get install -y \
    libyaml-dev \
    libosip2-dev \
    uthash-dev \
    libzmq3-dev \
    libjudy-dev \
    libmicrohttpd-dev \
    libjson-c-dev \
    libssl-dev \
    libsqlcipher-dev \
    librabbitmq-dev \
    libb64-dev \
    libgoogle-perftools-dev \
    uuid-dev \
    rabbitmq-server \
    libtrace4-dev \
    zlib1g-dev \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Install libwandio1-dev (contiene libwandder2 ≥ 2.0.13)
RUN apt-get update && apt-get install -y libwandio1-dev \
    && apt-get clean && rm -rf /var/lib/apt/lists/*
  
RUN git clone https://github.com/LibtraceTeam/libwandder.git && \
    cd libwandder && \
    ./bootstrap.sh && \
    ./configure && \
    make && \
    make install
RUN cd ..
    
RUN apt-get update && apt-get install -y wget unzip   
RUN wget https://github.com/OpenLI-NZ/openli/archive/refs/tags/1.1.13-1.zip
RUN apt-get install unzip
RUN unzip 1.1.13-1.zip
RUN cd openli-1.1.13-1 && \
    ./bootstrap.sh && \
    ./configure && \
    make && \
    make install
RUN cd ..

RUN apt-get -y update && apt-get -y install \
        libtrace4-tools \
        openli-provisioner \
	rsyslog \
        iproute2 \
        iputils-ping \
        tcpdump \
        less \
        vim \
        nano \
        procps
RUN cd ..

RUN sed -i '/imklog/s/^/#/' /etc/rsyslog.conf

COPY provisioner-config.yaml /etc/openli/
COPY intercept-config.yaml /etc/openli/running-intercept-config.yaml
RUN chown openli:openli /etc/openli/*.yaml
COPY entrypoint.sh /entrypoint.sh

RUN mkdir /etc/openli/ssl
COPY ca-crt.pem /etc/openli/ssl/
COPY provisioner-crt.pem /etc/openli/ssl/
COPY provisioner-key.pem /etc/openli/ssl/

RUN chown openli:openli /etc/openli/ssl/*.pem
RUN chmod 644 /etc/openli/ssl/*-crt.pem
RUN chmod 600 /etc/openli/ssl/*-key.pem

COPY stop_provisioner.sh /usr/sbin/
COPY stop_rsyslog.sh /usr/sbin/

ENTRYPOINT ["/entrypoint.sh"]
