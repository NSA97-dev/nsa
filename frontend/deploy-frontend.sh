#!/bin/bash
set -xe

CONTAINER_NAME=sausage-frontend
NETWORK_NAME=sausage_network
FRONTEND_PORT=80:80
CONF_PATH="/tmp/${CI_PROJECT_NAME}/frontend/default.conf"

echo "$CI_REGISTRY_PASSWORD" | sudo docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin

sudo docker network create -d bridge "$NETWORK_NAME" 2>/dev/null || true

sudo docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

if ! sudo docker ps --filter "name=nginx-proxy" | grep nginx-proxy >/dev/null; then
    sudo docker run -d \
      --name nginx-proxy \
      --network "$NETWORK_NAME" \
      -p 80:80 \
      -v /var/run/docker.sock:/tmp/docker.sock:ro \
      -v /tmp/${CI_PROJECT_NAME}/frontend/nginx.tmpl:/app/nginx.tmpl:ro \
      jwilder/nginx-proxy:alpine
fi

sudo docker run -d \
    --name "$CONTAINER_NAME" \
    --network "$NETWORK_NAME" \
    -p "$FRONTEND_PORT" \
    --restart=on-failure:10 \
    -v "$CONF_PATH":/etc/nginx/conf.d/default.conf:ro \
    "$IMAGE_NAME"

echo "Frontend container started successfully!"
sudo docker ps --filter "name=$CONTAINER_NAME"
