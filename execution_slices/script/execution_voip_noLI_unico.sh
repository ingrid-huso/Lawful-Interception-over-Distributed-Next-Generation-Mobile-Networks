#!/bin/bash

# Set the input variables (ad esempio, 1 o 2)
input_var="1"
# Set the password
password="demo2025!"
# Set simulation number
num_sim=10
num_sim_half=1

#echo "$password" | sudo -S apt install dbus-x11
#echo "$password" | sudo -S apt install zip

#echo "$password" | sudo -S apt-get install -y xdotool

###15 SECONDI######
# Loop for 10 simulations

echo "START INTERCEPTION OF A 15-SECOND CALL"
for ((i=1; i<=$num_sim; i++)); do
    
    echo $i	
    
    gnome-terminal --title "start" -- bash -c "echo '$password' | sudo -S ./start_all_noLI.sh; sleep 5; exit" &
    sleep 140
    
    # Run Interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c "./intercept_all.sh $input_var; sleep 5; exit" <<< "$password" &
    
    echo "Intercept started, wait 15 seconds"  
    sleep 15
    #echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    gnome-terminal --title "receive"  -- bash -c "echo '$password' | sudo -S ./receive_15sec_noLI.sh; sleep 10; exit" &
    sleep 5
    
    # Run send.sh in a new terminal with input
    gnome-terminal --title "send"  -- bash -c "echo '$password' | sudo -S ./send_all.sh $input_var; sleep 5; exit" &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 35 # +20sec rispetto alla chiamata da 15/30, +25sec rispetto alla chiamata da 45sec, +30sec rispetto alla chiamata da 60sec
    
    # Run decipher.sh in a new terminal with input
    gnome-terminal --title "decipher"  -- bash -c "echo '$password' | sudo -S ./decipher_all.sh $input_var; sleep 5; exit" &
    
    #echo "Started decryption, wait 35 seconds"  
    # Please wait 1 minute
    sleep 10 # for every 100 MB, it should be increased to at least 120 seconds
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done
echo "======================================"
sleep 30

echo "START INTERCEPTION OF A 30-SECOND CALL"
###30 SECONDI###
#echo "$password" | sudo -S apt install dbus-x11
#echo "$password" | sudo -S apt install zip

#echo "$password" | sudo -S apt-get install -y xdotool

# Loop for 10 simulations
for ((i=1; i<=$num_sim; i++)); do
    
    echo $i	
    
    gnome-terminal --title "start" -- bash -c "echo '$password' | sudo -S ./start_all_noLI.sh; sleep 5; exit" &
    sleep 140
    
    # Run Interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c "./intercept_all.sh $input_var; sleep 5; exit" <<< "$password" &
    
    echo "Intercept started, wait 15 seconds"  
    sleep 15
    #echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    gnome-terminal --title "receive"  -- bash -c "echo '$password' | sudo -S ./receive_30sec_noLI.sh; sleep 10; exit" &
    sleep 5
    
    # Run send.sh in a new terminal with input
    gnome-terminal --title "send"  -- bash -c "echo '$password' | sudo -S ./send_all.sh $input_var; sleep 5; exit" &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 50 # +20sec rispetto alla chiamata da 15/30, +25sec rispetto alla chiamata da 45sec, +30sec rispetto alla chiamata da 60sec
    
    # Run decipher.sh in a new terminal with input
    gnome-terminal --title "decipher"  -- bash -c "echo '$password' | sudo -S ./decipher_all.sh $input_var; sleep 5; exit" &
    
    #echo "Started decryption, wait 35 seconds"  
    # Please wait 1 minute
    sleep 10 # for every 100 MB, it should be increased to at least 120 seconds
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

echo "======================================"
sleep 30


echo "START INTERCEPTION OF A 45-SECOND CALL"

###45 SECONDI###
for ((i=1; i<=$num_sim; i++)); do
    
    echo $i	
    
    gnome-terminal --title "start" -- bash -c "echo '$password' | sudo -S ./start_all_noLI.sh; sleep 5; exit" &
    sleep 140
    
    # Run Interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c "./intercept_all.sh $input_var; sleep 5; exit" <<< "$password" &
    
    echo "Intercept started, wait 15 seconds"  
    sleep 15
    #echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    gnome-terminal --title "receive"  -- bash -c "echo '$password' | sudo -S ./receive_45sec_noLI.sh; sleep 10; exit" &
    sleep 5
    
    # Run send.sh in a new terminal with input
    gnome-terminal --title "send"  -- bash -c "echo '$password' | sudo -S ./send_all.sh $input_var; sleep 5; exit" &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 65 # +20sec rispetto alla chiamata da 15/30, +25sec rispetto alla chiamata da 45sec, +30sec rispetto alla chiamata da 60sec
    
    # Run decipher.sh in a new terminal with input
    gnome-terminal --title "decipher"  -- bash -c "echo '$password' | sudo -S ./decipher_all.sh $input_var; sleep 5; exit" &
    
    #echo "Started decryption, wait 35 seconds"  
    # Please wait 1 minute
    sleep 10 # for every 100 MB, it should be increased to at least 120 seconds
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done

echo "======================================"
sleep 30
echo "START INTERCEPTION OF A 60-SECOND CALL"
###60 SECONDI#### 

for ((i=1; i<=$num_sim; i++)); do
    
    echo $i	
    
    gnome-terminal --title "start" -- bash -c "echo '$password' | sudo -S ./start_all_noLI.sh; sleep 5; exit" &
    sleep 140
    
    # Run Interception.sh in a new terminal with input 
    gnome-terminal --title "interception" -- bash -c "./intercept_all.sh $input_var; sleep 5; exit" <<< "$password" &
    
    echo "Intercept started, wait 15 seconds"  
    sleep 15
    #echo "finished 45 sec"
    
    # Run IRI.sh in a new terminal with input
    #echo "$password" | sudo -S gnome-terminal --title "IRI" -- bash -c ./IRI_all.sh &     
    
    #sleep 10
    
    # Run receive.sh in a new terminal with input
    gnome-terminal --title "receive"  -- bash -c "echo '$password' | sudo -S ./receive_60sec_noLI.sh; sleep 10; exit" &
    sleep 5
    
    # Run send.sh in a new terminal with input
    gnome-terminal --title "send"  -- bash -c "echo '$password' | sudo -S ./send_all.sh $input_var; sleep 5; exit" &
    
    echo "Wait for all background processes to finish"
    # Wait for all background processes to finish
    #wait
    #echo "ALL PROCESSES completed"
    
    sleep 80 # +20sec rispetto alla chiamata da 15/30, +25sec rispetto alla chiamata da 45sec, +30sec rispetto alla chiamata da 60sec
    
    # Run decipher.sh in a new terminal with input
    gnome-terminal --title "decipher"  -- bash -c "echo '$password' | sudo -S ./decipher_all.sh $input_var; sleep 5; exit" &
    
    #echo "Started decryption, wait 35 seconds"  
    # Please wait 1 minute
    sleep 10 # for every 100 MB, it should be increased to at least 120 seconds
    
    echo "$password" | sudo -S pkill -f "gnome-terminal --title interception"
    #echo "$password" | sudo -S pkill -f "gnome-terminal --title IRI"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title receive"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title send"
    echo "$password" | sudo -S pkill -f "gnome-terminal --title decipher"
    
    
done
echo "======================================"
sleep 30


cd ../pcap/
echo "$password" | sudo -S chmod ugo+rwx -R .
#echo "$password" | sudo -S zip -r 15sec_auto.zip 30-10_*/.
#echo "$password" | sudo -S chmod 777 15sec_auto.zip
#echo "$password" | sudo -S rm -R 26-10_*
