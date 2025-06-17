#!/bin/bash

AMR_IP="172.20.10.3"
USER="husarion"
DEPLOY_DIR="/home/husarion/"

# Copy docker-compose.yml file to AMR
scp -r ./docker-compose.yml $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./new_variant_nav2_params.yaml $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./nav2_params.yaml $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./multiple_points.py $USER@$AMR_IP:$DEPLOY_DIR

# SSH into AMR and deploy the containers
ssh $USER@$AMR_IP << 'EOF'
    set -e  # Exit on error

    cd /home/husarion/

    echo "Stopping and removing ALL containers..."
    docker rm -f $(docker ps -aq) 2>/dev/null || true

    echo "Pulling updated images..."
    docker compose pull

    echo "Starting containers..."
    docker compose up -d
EOF

echo "Deployment complete!"
