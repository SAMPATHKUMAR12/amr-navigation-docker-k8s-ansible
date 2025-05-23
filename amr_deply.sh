#!/bin/bash


AMR_IP=""
USER=""
DEPLOY_DIR=""


#copy docker-compose.yml file to AMR
scp -r docker-compose.yml $USER@$AMR_IP:$DEPLOY_DIR


#SSH into AMR and deploy the containers
ssh $USER@$AMR_IP << EOF
    cd $DEPLOY_DIR
    docker compose pull
    docker compose down
    docker compose up
EOF


echo "deployment complete!"