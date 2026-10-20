#!/bin/bash

# build of Open5GS and UERANSIM
cd ../open5gs/base 
sudo docker  build --no-cache --force-rm -t docker_open5gs_2_slices_core . && \
echo "Open5GS build completed"

cd ../ueransim
sudo docker  build --no-cache --force-rm -t docker_ueransim_2_slices_core . && \
echo "UERANSIM build completed"

cd ..
set -a 
source .env
sudo docker compose build --no-cache && \
echo "Open5GS and UERANSIM build completed"

# Display a menu with two options
PS3="Select an option: "
options=("ARM" "AMD64" "Exit")

select choice in "${options[@]}"; do
    case $choice in
        "ARM")
            echo "You chose the installation for AppleSilicon processors"
            cd ../openli-training-lab
            cd ./agency
            sudo docker  build --platform linux/amd64 --no-cache --force-rm -t openli-agency_2_slices_core . && \
            cd ../collector
            sudo docker  build --platform linux/amd64 --no-cache --force-rm -t openli-collector_2_slices_core . && \
            cd ../mediator
            sudo docker  build --platform linux/amd64 --no-cache --force-rm -t openli-mediator_2_slices_core . && \
            cd ../provisioner
            sudo docker  build --platform linux/amd64 --no-cache --force-rm -t openli-provisioner_2_slices_core . && \
            echo "OpenLI build completed"
            break;
            ;;	
        "AMD64")
            echo "You chose the installation for AMD64 processors"
            cd ../openli-training-lab
            cd ./agency
            sudo docker  build --no-cache --force-rm -t openli-agency_2_slices_core . && \
            cd ../collector
            sudo docker  build --no-cache --force-rm -t openli-collector_2_slices_core . && \
            cd ../mediator
            sudo docker  build --no-cache --force-rm -t openli-mediator_2_slices_core . && \
            cd ../provisioner
            sudo docker  build --no-cache --force-rm -t openli-provisioner_2_slices_core . && \
            echo "OpenLI build completed"
            break;
            ;;
        "Exit")
            echo "Exiting..."
            break
            ;;
        *)
            echo "Invalid choice, try again"
            ;;
    esac
done

echo "Build completed"

