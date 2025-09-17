#!/bin/bash
set -xe

CONTAINER_NAME="sausage-backend-report"
NETWORK_NAME="sausage_network"
HOST_PORT="8081"
CONTAINER_PORT="8080"

echo "${CI_REGISTRY_PASSWORD}" | sudo docker login -u "${CI_REGISTRY_USER}" --password-stdin "${CI_REGISTRY}"

sudo docker network create -d bridge ${NETWORK_NAME} || true

sudo docker rm -f ${CONTAINER_NAME} || true

sudo docker run -d \
  --name "${CONTAINER_NAME}" \
  --network "${NETWORK_NAME}" \
  -p "${HOST_PORT}:${CONTAINER_PORT}" \
  --restart=on-failure:10 \
  -env VIRTUAL_HOST=backend \
  -env VIRTUAL_PORT=8080 \
  -env PORT="${CONTAINER_PORT}" \
  -env SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
  "${IMAGE_NAME}"

echo "Backend report container started with load balancing configuration"