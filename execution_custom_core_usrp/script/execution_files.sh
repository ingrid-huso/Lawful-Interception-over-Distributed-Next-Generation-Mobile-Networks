#!/bin/bash

# Set the input variables (ad esempio, 1 o 2)
input_var="2"
# Set the password
password="demo2025!"
# Set simulation number
num_sim=1
num_sim_half=5

echo "$password" | sudo -S apt install dbus-x11
echo "$password" | sudo -S apt install zip

#echo "$password" | sudo -S apt-get install -y xdotool

#RUN start_all.sh WHENEVER THE FILE SIZE CHANGES (in extreme cases try down.sh)
# Loop for 10 simulations
for ((i=1; i<=$num_sim; i++)); do
    
    echo $i	
	
    # Run Interception.sh in a new terminal with input
    gnome-terminal --title "interception" -- bash -c "./intercept_all.sh $input_var; sleep 5; exit" <<< "$password" &
    
    echo "Intercept started, wait 15 seconds"  
    sleep 15
    echo "finished 15 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    gnome-terminal --title "receive"  -- bash -c "echo '$password' | sudo -S ./receive_all.sh $input_var; sleep 5; exit" &

    # Run send.sh in a new terminal with input
    gnome-terminal --title "send"  -- bash -c "echo '$password' | sudo -S ./send_all.sh $input_var; sleep 5; exit" &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 70 # 35 per 10KB; 70 per 100KB/1MB/10MB
    
    # Run decipher.sh in a new terminal with input
    gnome-terminal --title "decipher"  -- bash -c "echo '$password' | sudo -S ./decipher_all.sh $input_var; sleep 5; exit" &
    
    #echo "Decipher started, wait 25 seconds"  
    # Please wait 1 minute
    sleep 60 # 30 per 10KB; 60 per 100KB/1MB/10MB
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

cd ../pcap_files/
echo "$password" | sudo -S chmod ugo+rwx -R .
#echo "$password" | sudo -S zip -r 15sec_auto.zip 30-10_*/.
#echo "$password" | sudo -S chmod 777 15sec_auto.zip
#echo "$password" | sudo -S rm -R 26-10_*
