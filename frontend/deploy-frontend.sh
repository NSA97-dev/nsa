#!/bin/bash
set -xe

CONTAINER_NAME="sausage-frontend"
NETWORK_NAME="${NETWORK_NAME:-sausage_network}" 
FRONTEND_PORT="${FRONTEND_PORT:-80:80}"
CONF_PATH="/tmp/${CI_PROJECT_NAME}/frontend/default.conf"

echo "$CI_REGISTRY_PASSWORD" | sudo docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin

sudo docker network create -d bridge "$NETWORK_NAME" 2>/dev/null || true

OLD_FRONTEND=$(sudo docker ps -a -q --filter "name=${CONTAINER_NAME}")
if [ -n "$OLD_FRONTEND" ]; then
    sudo docker rm -f $OLD_FRONTEND
fi

#!/bin/bash
set -xe

CONTAINER_NAME="sausage-frontend"
NETWORK_NAME="${NETWORK_NAME:-sausage_network}" 
FRONTEND_PORT="${FRONTEND_PORT:-80:80}"
CONF_PATH="/tmp/${CI_PROJECT_NAME}/frontend/default.conf"

echo "$CI_REGISTRY_PASSWORD" | sudo docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin

sudo docker network create -d bridge "$NETWORK_NAME" 2>/dev/null || true

OLD_FRONTEND=$(sudo docker ps -a -q --filter "name=${CONTAINER_NAME}")
if [ -n "$OLD_FRONTEND" ]; then
    sudo docker rm -f $OLD_FRONTEND
fi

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
    -p "$F
