#!/bin/bash
set -xe

CONTAINER_NAME="sausage-frontend"
NETWORK_NAME="sausage_network"
FRONTEND_PORT="80:80"
CONF_PATH="/tmp/${CI_PROJECT_DIR}/frontend/default.conf"

echo "${CI_REGISTRY_PASSWORD}" | sudo docker login -u "${CI_REGISTRY_USER}" --password-stdin "${CI_REGISTRY}"

sudo docker network create -d bridge ${NETWORK_NAME} || true

sudo docker rm -f ${CONTAINER_NAME} || true

sudo docker run -d \
  --name ${CONTAINER_NAME} \
  --network ${NETWORK_NAME} \
  -p ${FRONTEND_PORT} \
  --restart=on-failure:10 \
  -v ${CONF_PATH}:/etc/nginx/conf.d/default.conf \
  ${CI_REGISTRY_IMAGE}/frontend:${VERSION}
