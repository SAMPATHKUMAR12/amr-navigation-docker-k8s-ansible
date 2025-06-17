#!/bin/bash

AMR_IP="172.20.10.3"
USER="husarion"
DEPLOY_DIR="/home/husarion"
SUDO_PASSWORD="husarion"

# SSH into AMR and clean up
ssh $USER@$AMR_IP << EOF
    set -e

    cd $DEPLOY_DIR

    echo "Deleting Kubernetes resources..."
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl delete -f kubernetes_files.yml --ignore-not-found

    echo "Deleting ConfigMap nav2-config (if any)..."
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl delete configmap nav2-config --ignore-not-found

    echo "Stopping and removing all Docker containers..."
    docker rm -f \$(docker ps -aq) 2>/dev/null || true

    echo "Deleting deployment files from $DEPLOY_DIR..."
    rm -f kubernetes_files.yml
    rm -f multiple_points.py
    rm -f new_variant_nav2_params.yaml
    rm -f nav2_params.yaml

    echo "Cleanup complete. Remaining files in $DEPLOY_DIR:"
    ls -al $DEPLOY_DIR
EOF

echo "Cleanup complete on AMR!"
