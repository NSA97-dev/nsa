#!/bin/bash
set -xe

sudo docker login -u "${CI_REGISTRY_USER}" -p "${CI_REGISTRY_PASSWORD}" "${CI_REGISTRY}"

sudo docker network create -d bridge sausage-network || true

# Удаляем все существующие контейнеры бэкенда
sudo docker rm -f sausage-backend 2>/dev/null || true

# Запускаем контейнер бэкенда с переменными для балансировки
sudo docker run -d --name sausage-backend \
  --env VIRTUAL_HOST=backend \
  --env VIRTUAL_PORT=8080 \
  --env SPRING_DATASOURCE_URL="${SPRING_DATASOURCE_URL}" \
  --env SPRING_DATASOURCE_USERNAME="${SPRING_DATASOURCE_USERNAME}" \
  --env SPRING_DATASOURCE_PASSWORD="${SPRING_DATASOURCE_PASSWORD}" \
  --env SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
  --network=sausage_network \
  "${CI_REGISTRY_IMAGE}"/sausage-backend:${VERSION}

echo "Backend container started with load balancing configuration"