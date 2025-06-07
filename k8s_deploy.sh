#!/bin/bash

AMR_IP="172.20.10.3"
USER="husarion"
DEPLOY_DIR="/home/husarion/k8s-deploy"
SUDO_PASS="husarion"

echo "Copying Kubernetes manifests to $AMR_IP..."
scp -r ./kubernetes_manifests $USER@$AMR_IP:$DEPLOY_DIR

ssh -tt $USER@$AMR_IP << EOF
    set -e

    cd $DEPLOY_DIR/kubernetes_manifests

    echo "$SUDO_PASS" | sudo -S k3s kubectl delete -f . --ignore-not-found

    # Force delete pods stuck terminating (optional but useful)
    stuck_pods=\$(sudo k3s kubectl get pods -A --field-selector=status.phase=Terminating -o jsonpath='{range .items[*]}{.metadata.namespace}{" "}{.metadata.name}{"\\n"}{end}')
    if [ -n "\$stuck_pods" ]; then
      echo "Force deleting stuck pods..."
      while read -r ns pod; do
        echo "$SUDO_PASS" | sudo -S k3s kubectl delete pod "\$pod" -n "\$ns" --grace-period=0 --force || true
      done <<< "\$stuck_pods"
    fi

    sleep 10  # Wait for resources to settle

    echo "$SUDO_PASS" | sudo -S k3s kubectl apply -f .

    echo "$SUDO_PASS" | sudo -S k3s kubectl get pods -A
EOF

echo "Kubernetes deployment complete!"
