#!/bin/bash

set -e

echo "Stopping and removing all Docker Compose containers..."
docker compose down || true

echo "Force removing any remaining containers..."
docker rm -f $(docker ps -aq) 2>/dev/null || true

echo "Docker cleanup complete!"
