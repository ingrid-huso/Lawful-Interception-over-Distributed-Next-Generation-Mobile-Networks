from scapy.all import *
import sys

# Verify that there are at least two arguments (the script name is the first argument).
if len(sys.argv) < 3:
    print("Usage: python ethernet.py input.pcap output.pcap")
    sys.exit(1)  # Esci dallo script con stato di uscita 1 (errore)

# Define the path of the input and output PCAP files
IP_PCAP_PATH = sys.argv[1]
ETHERNET_PCAP_PATH = sys.argv[2]

# Load the input PCAP file
packets = rdpcap(IP_PCAP_PATH)

# Create a list to store new Ethernet packages
ethernet_packets = []

# Iterate through all packets in the PCAP file
for packet in packets:
    if IP in packet:
        # Extract the IP layer from the existing package
        ip_layer = packet[IP]
        
        # Create a new Ethernet packet with the IP address as payload
        ethernet_packet = Ether(dst="ff:ff:ff:ff:ff:ff", src="ff:ff:ff:ff:ff:ff") / ip_layer
        
        # Add the new Ethernet package to the list
        ethernet_packets.append(ethernet_packet)

# Write the new Ethernet packets to the output PCAP file
wrpcap(ETHERNET_PCAP_PATH, ethernet_packets)
