#!/bin/bash
set -e

# Переходим в директорию проекта
cd /home/${DEV_USER}/

# Останавливаем старые контейнеры
docker-compose down

# Обновляем образы
docker-compose pull

# Запускаем новые контейнеры
docker-compose up -d --scale web=5 

echo "✅ Deployment успешно завершен!"
