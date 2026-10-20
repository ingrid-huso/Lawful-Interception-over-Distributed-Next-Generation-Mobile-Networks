FROM ubuntu:focal
ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /home/openli-testagency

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
# Configure the WAND repository for libwandio (libwandder)
#RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libwandio/setup.deb.sh' | \
#    sudo -E bash

# Update packages and install required dependencies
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

# Install libwandio1-dev (contains libwandder2 ≥ 2.0.13)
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
        iproute2 \
        iputils-ping \
        tcpdump \
        less \
        tshark \
        vim \
        nano \
        procps \
        git gpp g++ make binutils pip && \
    pip install scapy && \
    git clone https://github.com/pjsip/pjproject.git && \
    cd ./pjproject && \
    export CFLAGS="$CFLAGS -fPIC" && \
    ./configure --enable-shared \
    --disable-video && \
    make dep all && \
    make && \
    make install && \
    make clean && \
    ldconfig && \
    cd .. && \
    git clone https://github.com/gteissier/srtp-decrypt.git && \
    apt-get install -y libpcap-dev libgcrypt-dev && \
    cd ./srtp-decrypt && \
    make
    
RUN apt-get -y install python3.pip && \ 
    pip install --upgrade pip && \
    pip install libnum && \
    pip install pycryptodome && \ 
    pip install tate_bilinear_pairing && \
    pip install scapy
RUN cd ..

RUN apt-get -y update && apt-get -y install build-essential
RUN apt-get -y update && apt-get -y install git
RUN apt-get -y update && apt-get install libpcap-dev
RUN apt-get -y update
#RUN cd build
#RUN make
    
RUN apt-get -y update && apt-get -y install build-essential cmake
RUN apt-get -y update && apt-get -y install git procps curl file pkg-config zip unzip
RUN apt-get -y update && apt-get install libpcap-dev 
# Install PcapPlusPlus from source
RUN git clone https://github.com/seladb/PcapPlusPlus.git /opt/PcapPlusPlus && \
    cd /opt/PcapPlusPlus && \
    mkdir build && cd build && \
    cmake .. && \
    make -j$(nproc) && \
    make install && \
    ldconfig && \
    rm -rf /opt/PcapPlusPlus
RUN cd ..
   
COPY README /home/openli-testagency
COPY util /home/openli-testagency/util
COPY util/util_files /home/openli-testagency/util/util_files
COPY KeyEscrow /home/openli-testagency
