#!/bin/bash
set -xe

CONTAINER_NAME="${CONTAINER_NAME:-sausage-backend}"
NETWORK_NAME="${NETWORK_NAME:-sausage_network}" 
IMAGE_NAME="${IMAGE_NAME:-${CI_REGISTRY_IMAGE}/sausage-backend:${VERSION}}"

echo "${CI_REGISTRY_PASSWORD}" | sudo docker login -u "${CI_REGISTRY_USER}" --password-stdin "${CI_REGISTRY}"

OLD_CONTAINERS=$(sudo docker ps -a -q --filter "name=${CONTAINER_NAME}")
if [ -n "$OLD_CONTAINERS" ]; then
    sudo docker rm -f $OLD_CONTAINERS
fi

sudo docker run -d \
    --name "$CONTAINER_NAME" \
    --env SPRING_DATASOURCE_URL="$SPRING_DATASOURCE_URL" \
    --env SPRING_DATASOURCE_USERNAME="$SPRING_DATASOURCE_USERNAME" \
    --env SPRING_DATASOURCE_PASSWORD="$SPRING_DATASOURCE_PASSWORD" \
    --env SPRING_DATA_MONGODB_URI="$SPRING_DATA_MONGODB_URI" \
    --env VIRTUAL_HOST=backend \
    --env VIRTUAL_PORT=8080 \
    --network "sausage_network" \
    --restart=on-failure:10 \
    "$IMAGE_NAME"

echo "Backend container started successfully!"
