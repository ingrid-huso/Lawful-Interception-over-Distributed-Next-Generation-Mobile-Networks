#!/bin/bash

password="demo2025!"
# Display a menu with two options
PS3="Select an option: "
options=("VoIP" "Files")
# Set the input variables (ad esempio, 1 o 2)
input_var="1"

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
        ./VoIP/IRI.sh <<< "$password"
        ;;
    "Files")
        ./Files/IRI.sh <<< "$password"
        ;;
    "Exit")
        echo "Exiting..."
        ;;
    *)
        echo "Invalid choice"
        ;;
esac
