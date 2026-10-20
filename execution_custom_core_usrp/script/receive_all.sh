#!/bin/bash

password="demo2025!"
# Display a menu with two options
PS3="Select an option: "
options=("VoIP" "Files")
# Set the input variables (ad esempio, 1 o 2)
input_var=$1
##echo "Select an option:"
##echo "1) VoIP"
##echo "2) Files"
##read -p "Enter 1 o 2: " input_var
# Automatically set the option based on input_var

case "$input_var" in
    "1")
        choice="VoIP"
        ;;
    "2")
        choice="Files"
        ;;
    *)
        echo "Invalid input_var"
        exit 1
        ;;
esac

case $choice in
    "VoIP")
        ./VoIP/receive_call.sh <<< "$password"
        ;;
    "Files")
        ./Files/receive_file.sh 1234 <<< "$password"
        ;;
    "Exit")
        echo "Exiting..."
        ;;
    *)
        echo "Invalid choice"
        ;;
esac

