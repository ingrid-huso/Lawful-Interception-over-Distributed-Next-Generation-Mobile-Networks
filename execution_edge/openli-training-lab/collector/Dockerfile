FROM ubuntu:focal
ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /home/openli-coll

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
	rsyslog \
        iputils-ping \
        iproute2 \
        tcpdump \
        less \
        tshark \
        vim \
        nano \
        procps \
        openli-collector
RUN cd ..

RUN sed -i '/imklog/s/^/#/' /etc/rsyslog.conf

COPY collector-config.yaml /etc/openli/
COPY entrypoint.sh /entrypoint.sh
RUN mkdir /home/openli-coll/pcaps/
COPY openli-lab-pcaps.tar.gz /home/openli-coll/pcaps/
RUN cd pcaps && tar -xvzf openli-lab-pcaps.tar.gz && rm openli-lab-pcaps.tar.gz

RUN mkdir /etc/openli/ssl
COPY ca-crt.pem /etc/openli/ssl/
COPY collector-crt.pem /etc/openli/ssl/
COPY collector-key.pem /etc/openli/ssl/

RUN chmod 644 /etc/openli/ssl/*-crt.pem
RUN chmod 600 /etc/openli/ssl/*-key.pem

RUN chown rabbitmq:rabbitmq /etc/openli/ssl/*.pem

COPY rabbitmq.conf /home/openli-coll
COPY README /home/openli-coll
COPY stop_rsyslog.sh /usr/sbin
COPY stop_collector.sh /usr/sbin
COPY stop_rabbitmq.sh /usr/sbin

ENTRYPOINT ["/entrypoint.sh"]
