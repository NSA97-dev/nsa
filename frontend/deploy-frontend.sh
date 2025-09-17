#!/bin/bash
set -xe

CONTAINER_NAME=sausage-frontend
NETWORK_NAME=sausage_network
FRONTEND_PORT=80:80

echo "$CI_REGISTRY_PASSWORD" | sudo docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin

# Создаем сеть если не существует
sudo docker network create -d bridge "$NETWORK_NAME" 2>/dev/null || true

# Удаляем старый контейнер фронтенда если существует
OLD_FRONTEND=$(sudo docker ps -a -q --filter name=$CONTAINER_NAME)
if [ -n "$OLD_FRONTEND" ]; then
    sudo docker rm -f "$OLD_FRONTEND"
fi

echo "Starting frontend container: $IMAGE_NAME"
sudo docker run -d \
  --name "$CONTAINER_NAME" \
  --network "$NETWORK_NAME" \
  -p "$FRONTEND_PORT" \
  -v /var/run/docker.sock:/tmp/docker.sock:ro \
  -e DEFAULT_HOST=backend \
  --restart=on-failure:10 \
  "$IMAGE_NAME"

echo "Frontend container started successfully!"
echo "Container status:"
sudo docker ps --filter "name=$CONTAINER_NAME"