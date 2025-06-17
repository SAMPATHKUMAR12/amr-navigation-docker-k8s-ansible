#!/bin/bash

AMR_IP="172.20.10.3"
USER="husarion"
DEPLOY_DIR="/home/husarion/"

GOALS="$1"  # Goals passed as first argument

# Copy files as before
scp -r ./docker-compose.yml $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./multiple_points.py $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./new_variant_nav2_params.yaml $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./nav2_params.yaml $USER@$AMR_IP:$DEPLOY_DIR

ssh $USER@$AMR_IP << EOF
    set -e
    cd $DEPLOY_DIR

    echo "Stopping and removing ALL containers..."
    docker rm -f \$(docker ps -aq) 2>/dev/null || true

    echo "Pulling updated images..."
    docker compose pull

    echo "Starting containers with goals..."
    # Pass GOALS environment variable to docker compose command
    GOALS="$GOALS" docker compose up -d
EOF

echo "Deployment complete!"


