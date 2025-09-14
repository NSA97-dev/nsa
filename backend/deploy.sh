#!/bin/bash
set -xe

sudo docker login -u "${CI_REGISTRY_USER}" -p "${CI_REGISTRY_PASSWORD}" "${CI_REGISTRY}"
sudo docker network create -d bridge sausage_network || true
sudo docker rm -f sausage-backend || true

sudo docker run -d --name sausage-backend \
    -e SPRING_DATASOURCE_URL="$SPRING_DATASOURCE_URL" \
    -e SPRING_DATASOURCE_USERNAME="$SPRING_DATASOURCE_USERNAME" \
    -e SPRING_DATASOURCE_PASSWORD="$SPRING_DATASOURCE_PASSWORD" \
    -e SPRING_DATA_MONGODB_URI="$SPRING_DATA_MONGODB_URI" \
    --network=sausage_network \
    "${CI_REGISTRY_IMAGE}"/sausage-backend:${VERSION}