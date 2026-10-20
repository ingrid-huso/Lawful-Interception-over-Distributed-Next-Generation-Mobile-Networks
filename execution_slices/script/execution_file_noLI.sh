#!/bin/bash

# Set the input variables (ad esempio, 1 o 2)
input_var="2"
# Set the password
password="demo2025!"
# Set simulation number
num_sim=1
num_sim_half=1

#echo "$password" | sudo -S apt install dbus-x11
#echo "$password" | sudo -S apt install zip

#echo "$password" | sudo -S apt-get install -y xdotool

###15 SECONDI######
# Loop for 10 simulations

echo "START FILE INTERCEPTION"
for ((i=1; i<=$num_sim; i++)); do
    
    echo $i	
    
    #gnome-terminal --title "start" -- bash -c "echo '$password' | sudo -S ./start_all_noLI.sh; sleep 5; exit" &
    #sleep 140
    
    # Run Interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c "./intercept_all.sh $input_var; sleep 5; exit" <<< "$password" &
    
    echo "Intercept started, wait 15 seconds"  
    sleep 15
    #echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    gnome-terminal --title "receive"  -- bash -c "echo '$password' | sudo -S ./receive_all.sh $input_var; sleep 35; exit" & #10 per 10kb ; 35
    sleep 5
    
    # Run send.sh in a new terminal with input
    gnome-terminal --title "send"  -- bash -c "echo '$password' | sudo -S ./send_all.sh $input_var; sleep 35; exit" & #10 per 10kb ; 35
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 40 #40;70;120
    # Run decipher.sh in a new terminal with input
    gnome-terminal --title "decipher"  -- bash -c "echo '$password' | sudo -S ./decipher_all.sh $input_var; sleep 5; exit" &
    
    #echo "Started decryption, wait 35 seconds"  
    # Please wait 1 minute
    sleep 10 # 10 per 10,100kb ; 20 per 1,10MB
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

cd ../pcap_files/
echo "$password" | sudo -S chmod ugo+rwx -R .
#echo "$password" | sudo -S zip -r 15sec_auto.zip 30-10_*/.
#echo "$password" | sudo -S chmod 777 15sec_auto.zip
#echo "$password" | sudo -S rm -R 26-10_*
