FROM ubuntu:focal
ENV DEBIAN_FRONTEND=noninteractive

WORKDIR /home/tka

RUN apt-get -y update && apt-get -y install \
            apt-transport-https \
            curl \
            gnupg \
            lsb-release

RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libwandio/cfg/setup/bash.deb.sh' | bash
RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libwandder/cfg/setup/bash.deb.sh' | bash
RUN curl -1sLf 'https://dl.cloudsmith.io/public/wand/libtrace/cfg/setup/bash.deb.sh' | bash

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

RUN apt-get -y update && apt-get -y install build-essential
RUN apt-get -y update && apt-get -y install git
RUN apt-get -y update && apt-get install libpcap-dev
RUN apt-get -y update

    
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
    
COPY README /home/tka
COPY util /home/tka/util
COPY KeyEscrow /home/
COPY util/util_files /home/tka/util/util_files
COPY ./start.sh /
