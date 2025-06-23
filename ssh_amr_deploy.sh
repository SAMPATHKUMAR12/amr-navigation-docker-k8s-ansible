#!/bin/bash

DEPLOY_DIR="."  # Current directory
GOALS="$1"      # Goals passed as the first argument

if [ -z "$GOALS" ]; then
  echo "Usage: ./deploy.sh \"x1,y1,w1;x2,y2,w2;...\""
  exit 1
fi

echo "Stopping and removing ALL containers..."
docker rm -f $(docker ps -aq) 2>/dev/null || true

echo "Pulling updated images..."
docker compose pull

echo "Starting containers with goals..."
# Pass GOALS environment variable to docker compose command
GOALS="$GOALS" docker compose up -d

echo "Local deployment complete!"
