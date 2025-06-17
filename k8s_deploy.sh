#!/bin/bash

AMR_IP="172.20.10.3"
USER="husarion"
DEPLOY_DIR="/home/husarion"
SUDO_PASSWORD="husarion"

# Create deployment directory on AMR
ssh $USER@$AMR_IP "mkdir -p $DEPLOY_DIR"

# Copy Kubernetes YAML files and parameter files to AMR
scp -r kubernetes_files.yml $USER@$AMR_IP:$DEPLOY_DIR/
scp -r multiple_points.py $USER@$AMR_IP:$DEPLOY_DIR/
scp -r ./new_variant_nav2_params.yaml $USER@$AMR_IP:$DEPLOY_DIR
scp -r ./nav2_params.yaml $USER@$AMR_IP:$DEPLOY_DIR

# SSH into AMR and deploy
ssh $USER@$AMR_IP << EOF
    set -e

    cd /home/husarion

    echo "Deleting Kubernetes resources..."
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl delete -f kubernetes_files.yml --ignore-not-found

    echo "Deleting existing ConfigMap (if any)..."
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl delete configmap nav2-config --ignore-not-found

    echo "Creating new ConfigMap from new_variant_nav2_params.yaml..."
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl create configmap nav2-config --from-file=new_variant_nav2_params.yaml


    echo "Removing ALL Docker containers..."
    docker rm -f \$(docker ps -aq) 2>/dev/null || true

    echo "Applying Kubernetes manifests..."
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl apply -f kubernetes_files.yml

    echo "Deployment complete. Current status:"
    echo "$SUDO_PASSWORD" | sudo -S KUBECONFIG=/etc/rancher/k3s/k3s.yaml kubectl get all
EOF

echo "Kubernetes deployment complete!"
