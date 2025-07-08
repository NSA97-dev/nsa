#!/bin/bash
set -xe

# Обновляем unit-файл
sudo cp sausage-store-backend.service /etc/systemd/system/sausage-store-backend.service

# Путь к каталогу и JAR-файлу
DEPLOY_DIR="/opt/sausage-store/bin"
JAR_NAME="sausage-store-${VERSION}.jar"
TARGET_JAR="${DEPLOY_DIR}/sausage-store.jar"

# Скачиваем JAR-артефакт
curl -fSL -u "${NEXUS_REPO_USER}:${NEXUS_REPO_PASS}" \
  -o "${JAR_NAME}" \
  "${NEXUS_REPO_URL%/}/${NEXUS_REPO_BACKEND_NAME}/com/yandex/practicum/devops/sausage-store/${VERSION}/${JAR_NAME}"

# Создаём директорию деплоя, если её нет
sudo mkdir -p "${DEPLOY_DIR}"

# Копируем новый JAR и создаём/обновляем симлинк
sudo cp "${JAR_NAME}" "${DEPLOY_DIR}/${JAR_NAME}"
sudo ln -sf "${DEPLOY_DIR}/${JAR_NAME}" "${TARGET_JAR}"

# Обновляем конфигурацию systemd и перезапускаем сервис
sudo systemctl daemon-reload
sudo systemctl restart sausage-store-backend
sudo systemctl status sausage-store-backend --no-pager --lines=10