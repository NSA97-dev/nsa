#!/bin/bash
set -xe

cd "$(dirname "$0")"

echo "${CI_REGISTRY_PASSWORD}" | sudo docker login "${CI_REGISTRY}" -u "${CI_REGISTRY_USER}" --password-stdin

sudo docker network create -d bridge sausage_network || true
sudo docker rm -f sausage-frontend || true

sudo docker run -d \
  --name sausage-frontend \
  -p 80:80 \
  --restart=on-failure:10 \
  --network=sausage_network \
  -v /tmp/${CI_PROJECT_NAME}/frontend/default.conf:/etc/nginx/conf.d/default.conf:ro \
  "${CI_REGISTRY_IMAGE}/frontend:${VERSION}"
