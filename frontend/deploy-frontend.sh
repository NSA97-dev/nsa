#!/bin/bash
set -xe

DEPLOY_DIR="/opt/sausage-store/static/dist"
VERSION="${VERSION}"
ARCHIVE="sausage-store-${VERSION}.tar.gz"
NEXUS_URL="${NEXUS_REPO_URL}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/${ARCHIVE}"

cd /tmp
curl -fSL -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" -o "$ARCHIVE" "$NEXUS_URL"

sudo rm -rf "${DEPLOY_DIR:?}"/*
sudo mkdir -p "$DEPLOY_DIR"
sudo tar -xzf "$ARCHIVE" -C "$DEPLOY_DIR" --strip-components=1
sudo chown -R frontend:frontend "$DEPLOY_DIR"

sudo systemctl reload nginx