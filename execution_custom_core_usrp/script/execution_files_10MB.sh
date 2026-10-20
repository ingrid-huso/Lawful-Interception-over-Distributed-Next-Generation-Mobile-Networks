#!/bin/bash

# Set the input variables (ad esempio, 1 o 2)
input_var="2"
# Set the password
password="demo2025!"
# Set simulation number
num_sim=100
num_sim_half=25

echo "$password" | sudo -S apt install dbus-x11
echo "$password" | sudo -S apt install zip

#echo "$password" | sudo -S apt-get install -y xdotool


# Loop for 10 simulations
for ((i=1; i<=$num_sim_half; i++)); do
    
    echo $i	
	
    # Run interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c ./intercept_all.sh <<< "$password" &
    
    echo "Intercept started, wait 45 seconds"  
    sleep 45
    echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    echo "$password" | sudo -S gnome-terminal --title "receive" -- bash -c ./receive_all.sh &

    # Run send.sh in a new terminal with input
    echo "$password" | sudo -S gnome-terminal --title "send" -- bash -c -- ./send_all.sh &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 45 # for every 100 MB, it should be increased to at least 40 seconds
    
    # Run decipher.sh in a new terminal with input
    # echo "$password" | sudo -S gnome-terminal --title "decipher" -- bash -c -- ./decipher_all.sh &
    
    #echo "Decipher started, wait 25 seconds"  
    # wait 1 minute
    #sleep 25 # for every 100 MB, it should be increased to at least 120 seconds
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    # echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

 echo "$password" | sudo -S gnome-terminal --title "start" -- bash -c ./start_all.sh &
 sleep 300


# Loop for 10 simulations
for ((i=1; i<=$num_sim_half; i++)); do
    
    echo $i	
	
    # Run Interception.sh in a new terminal with input  
    gnome-terminal --title "interception" -- bash -c ./intercept_all.sh <<< "$password" &
    
    echo "Intercept started, wait 45 seconds"  
    sleep 45
    echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input  
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input  
    echo "$password" | sudo -S gnome-terminal --title "receive" -- bash -c ./receive_all.sh &

    # Run send.sh in a new terminal with input  
    echo "$password" | sudo -S gnome-terminal --title "send" -- bash -c -- ./send_all.sh &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 45
    
    # Run decipher.sh in a new terminal with input  
    #echo "$password" | sudo -S gnome-terminal --title "decipher" -- bash -c -- ./decipher_all.sh &
    
    #echo "Decipher started, wait 70 seconds"  
    # wait 1 minute
    #sleep 70
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

echo "$password" | sudo -S pkill -f "gnome-terminal --title start"

 echo "$password" | sudo -S gnome-terminal --title "start" -- bash -c ./start_all.sh &
 sleep 300


# Loop for 10 simulations
for ((i=1; i<=$num_sim_half; i++)); do
    
    echo $i	
	
    # Run Interception.sh in a new terminal with input  
    gnome-terminal --title "interception" -- bash -c ./intercept_all.sh <<< "$password" &
    
    echo "Intercept started, wait 45 seconds"  
    sleep 45
    echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input  
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input  
    echo "$password" | sudo -S gnome-terminal --title "receive" -- bash -c ./receive_all.sh &

    # Run send.sh in a new terminal with input  
    echo "$password" | sudo -S gnome-terminal --title "send" -- bash -c -- ./send_all.sh &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 45
    
    # Run decipher.sh in a new terminal with input  
    #echo "$password" | sudo -S gnome-terminal --title "decipher" -- bash -c -- ./decipher_all.sh &
    
    #echo "Decipher started, wait 70 seconds"  
    # wait 1 minute
    #sleep 70
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

echo "$password" | sudo -S pkill -f "gnome-terminal --title start"

 echo "$password" | sudo -S gnome-terminal --title "start" -- bash -c ./start_all.sh &
 sleep 300


# Loop for 10 simulations
for ((i=1; i<=$num_sim_half; i++)); do
    
    echo $i	
	
    # Run interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c ./intercept_all.sh <<< "$password" &
    
    echo "Intercept started, wait 45 seconds"  
    sleep 45
    echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input 
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input 
    echo "$password" | sudo -S gnome-terminal --title "receive" -- bash -c ./receive_all.sh &

    # Run send.sh in a new terminal with input 
    echo "$password" | sudo -S gnome-terminal --title "send" -- bash -c -- ./send_all.sh &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 45
    
    # Run decipher.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "decipher" -- bash -c -- ./decipher_all.sh &
    
    #echo "Decipher started, wait 70 seconds"  
    #sleep 70
    #echo "finished 70 sec"
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

echo "$password" | sudo -S pkill -f "gnome-terminal --title start"


cd ../pcap_files/
echo "$password" | sudo -S chmod 777 -R 6-03_*
#echo "$password" | sudo -S zip -r 15sec_auto.zip 30-10_*/.
#echo "$password" | sudo -S chmod 777 15sec_auto.zip
#echo "$password" | sudo -S rm -R 26-10_*
