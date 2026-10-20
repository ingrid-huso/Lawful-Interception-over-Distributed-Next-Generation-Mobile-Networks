from scapy.all import *
from scapy.layers.http import *
from scapy.contrib.gtp import *
import os
import sys
import subprocess
from pathlib import Path
from os import chdir

#Function to write packets to a .pcap file
def writepacket(packet, filteredfile):
	wrpcap(filteredfile, packet, append=True)

#Defining file names
originalfile = sys.argv[1]
filedirectory = "/home/openli-testagency/util/util_files"
filteredfileTCP = f"{filedirectory}/filtered_files/filteredTCP.pcap"
filteredfile = f"{filedirectory}/filtered_files/filtered.pcap"

#reading a .pcap file
a = rdpcap(originalfile)
sessions = a.sessions()


#Checking for the presence of a write.pcap file
#If the file is present, it is deleted and then an empty file is created. If the file is not present, an empty file is created directly.
if os.path.exists(filteredfile):
        os.remove(filteredfile)
if os.path.exists(filteredfileTCP):
        os.remove(filteredfileTCP)
Path(filteredfile).touch()
Path(filteredfileTCP).touch()

#All packages in the file are read and, if the session container layer is present, they are written to a file.
foundTCP = False
for session in sessions:
        for packet in sessions[session]:
                #print(packet)
                if TCP in packet:
                        writepacket(packet, filteredfile)

                        layer = packet[TCP].payload
                        #print(layer)
                        if packet[IP].dst == "10.45.0.3" and packet[IP].src == "10.45.0.2":
                                        #print(packet)
                                        writepacket(packet, filteredfileTCP)
                                        foundTCP = True

if foundTCP == True:
        os.system(f"/home/linuxbrew/.linuxbrew/bin/TcpReassembly -s -r {filedirectory}/filtered_files/filteredTCP.pcap -o {filedirectory}/reassembled_files")

os.system(f"mv {filedirectory}/reassembled_files/*.txt {filedirectory}/reassembled_files/reassembled_file.txt")
