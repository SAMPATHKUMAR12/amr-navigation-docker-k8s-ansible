#!/bin/bash

AMR_IP="172.20.10.3"
USER="husarion"

ssh $USER@$AMR_IP << 'EOF'
    echo "Stopping all running containers..."
    docker compose down

    echo "Removing all containers..."
    docker rm -f \$(docker ps -aq) 2>/dev/null || true

    echo "Cleanup complete!"
EOF
