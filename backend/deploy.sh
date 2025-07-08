#!/bin/bash
set -xe

# Названия и пути
DEPLOY_DIR=/opt/sausage-store/bin
JAR_NAME=sausage-store-${VERSION}.jar
TARGET_JAR=${DEPLOY_DIR}/sausage-store.jar

# Обновляем systemd unit
sudo cp sausage-store-backend.service /etc/systemd/system/sausage-store-backend.service

# Скачиваем JAR из Nexus
curl -fSL -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" \
  -o "${JAR_NAME}" \
  "${NEXUS_REPO_URL%/}/repository/std-042-07-backend/${NEXUS_REPO_BACKEND_NAME}com/yandex/practicum/devops/sausage-store/${VERSION}/${JAR_NAME}"

# Обновляем JAR-файл приложения
sudo mkdir -p "${DEPLOY_DIR}"
sudo cp "${JAR_NAME}" "${TARGET_JAR}"

# Перезагружаем systemd и рестартим сервис
sudo systemctl daemon-reload
sudo systemctl restart sausage-store-backend