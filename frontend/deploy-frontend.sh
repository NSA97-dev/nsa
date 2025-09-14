#!/bin/bash
set -xe

cd "$(dirname "$0")"

sudo docker login -u "${CI_REGISTRY_USER}" -p "${CI_REGISTRY_PASSWORD}" "${CI_REGISTRY}"

sudo docker network create -d bridge sausage_network || true

sudo docker rm -f sausage-frontend || true

sudo docker run -d \
  --name sausage-frontend \
  -p 80:80 \
  --restart=on-failure:10 \
  --network=sausage_network \
  -v /tmp/${CI_PROJECT_DIR}/frontend/default.conf:/etc/nginx/conf.d/default.conf:ro \
  "${CI_REGISTRY_IMAGE}"/sausage-frontend:${VERSION}
