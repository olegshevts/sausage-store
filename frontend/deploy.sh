#!/bin/bash

set -xe

# Определяем директорию для скачивания
DEPLOY_DIR="/var/www-data/dist"
ARCHIVE_PATH="/tmp/sausage-store-${VERSION}.tar.gz"

sudo cp -rf sausage-store-frontend.service /etc/systemd/system/sausage-store-frontend.service

# Убедимся, что нужная директория существует
mkdir -p ${DEPLOY_DIR}

# Скачиваем артефакт с Nexus
echo "Скачиваем артефакт фронтенда с Nexus..."
curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o ${ARCHIVE_PATH} ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/sausage-store-${VERSION}.tar.gz

# Проверим, что файл был скачан
if [ ! -f ${ARCHIVE_PATH} ]; then
  echo "Ошибка скачивания архива с артефактом!"
  exit 1
fi

# Разархивируем архив в целевую директорию
echo "Разархивируем файл в ${DEPLOY_DIR}..."
tar -xvzf ${ARCHIVE_PATH} -C ${DEPLOY_DIR}

# Устанавливаем нужные права доступа
echo "Устанавливаем права доступа..."
chown -R frontend:frontend ${DEPLOY_DIR}

# Удаляем временный архив
rm -f ${ARCHIVE_PATH}

echo "Деплой завершен успешно!"
