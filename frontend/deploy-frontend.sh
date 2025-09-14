set -xe

cd "$(dirname "$0")"

FRONTEND_CONTAINER=sausage-frontend
NETWORK=sausage_network
NGINX_CONF="/tmp/${CI_PROJECT_NAME}/frontend/default.conf"


echo "$CI_REGISTRY_PASSWORD" | sudo docker login "$CI_REGISTRY" -u "$CI_REGISTRY_USER" --password-stdin
sudo docker network create -d bridge "$NETWORK" || true
sudo docker rm -f "$FRONTEND_CONTAINER" || true

sudo docker run -d \
    --name "$FRONTEND_CONTAINER" \
    --network "$NETWORK" \
    -p 80:80 \
    --restart=on-failure:10 \
    -v "$NGINX_CONF":/etc/nginx/conf.d/default.conf:ro \
    "$IMAGE_NAME"