#!/bin/bash
set -xe

CONTAINER_NAME=sausage-frontend
NETWORK_NAME=sausage_network
FRONTEND_PORT=80:80
CONF_PATH="/tmp/${CI_PROJECT_NAME}/frontend/default.conf"

# Логинимся в registry
echo "$CI_REGISTRY_PASSWORD" | sudo docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin

# Создаем сеть (игнорируем ошибку если уже существует)
sudo docker network create -d bridge "$NETWORK_NAME" 2>/dev/null || true

# Удаляем старый контейнер (игнорируем ошибку если не существует)
sudo docker rm -f "$CONTAINER_NAME" 2>/dev/null || true

# Ждем доступность бэкенда (максимум 2 минуты)
#echo "Waiting for backend to be available..."
#MAX_WAIT=120
#WAIT_TIME=0
#while [ $WAIT_TIME -lt $MAX_WAIT ]; do
 #   if curl -s http://localhost:8080/api/ > /dev/null || curl -s http://sausage-backend:8080/api/ > /dev/null; then
 #       echo "Backend is available!"
  #      break
 #   fi
  #  echo "Backend not available yet, waiting 5 seconds..."
  #  sleep 5
  #  WAIT_TIME=$((WAIT_TIME + 5))
#done

# Запускаем контейнер фронтенда
echo "Starting frontend container: $IMAGE_NAME"
sudo docker run -d \
    --name "$CONTAINER_NAME" \
    --network "$NETWORK_NAME" \
    -p "$FRONTEND_PORT" \
    --restart=on-failure:10 \
    -v "$CONF_PATH":/etc/nginx/conf.d/default.conf:ro \
    "$IMAGE_NAME"

echo "Frontend container started successfully!"
echo "Container status:"
sudo docker ps --filter "name=$CONTAINER_NAME"