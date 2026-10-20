#!/bin/bash

cd ..

# Backup Directory
backup_dir="backup_containers"

# Creating the backup directory
mkdir -p $backup_dir

# List all running containers
containers=$(docker ps -q)

# Loop through containers and create backups
for container in $containers; do
    container_name=$(docker inspect -f '{{.Name}}' $container | sed 's/\///')  # Removes the initial “/” from the name
    backup_file="$backup_dir/${container_name}.tar"
    docker export $container > $backup_file
done

# Compress backups
tar -czvf $backup_dir.tar.gz $backup_dir

echo "Backup completed"
