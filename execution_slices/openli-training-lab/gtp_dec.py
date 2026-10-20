import ipaddress
from scapy.all import *
from scapy.layers.http import *
from scapy.contrib.gtp import *   # essential for scapy to see the GTP layer
import os
import sys
import subprocess
from pathlib import Path
from os import chdir

# s = conf.L2socket(iface="eth1")
GTP_PCAP_PATH = sys.argv[1]   # first argument function
TCP_PCAP_PATH = sys.argv[2]   # second argument function


def findGTPUDP(packet):
	found_packet = packet
	#print(packet)
	trovato = False
	if UDP in packet:
		if packet[UDP].sport == 2152 or packet[UDP].dport == 2152:
			layer = packet[UDP].payload
			found_packet = layer[IP]
			#print(found_packet)
			trovato = True
	return found_packet, trovato


# Upload the original pcap file
packets = rdpcap(GTP_PCAP_PATH)

gtp_decapsulated_packets = []


# Extracts the GTP level of each packet
for packet in packets:
    dec_packet, found = findGTPUDP(packet)
    if found:
        ip = dec_packet[IP]
        ether = Ether(dst="ff:ff:ff:ff:ff:ff", src=packet[Ether].src)
        #print(ether)
        gtp_decapsulated_packets.append(ether/dec_packet)
	    

# Create pcap file containing the new TCP packets
wrpcap(TCP_PCAP_PATH, gtp_decapsulated_packets)

