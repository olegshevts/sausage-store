#!/bin/bash

set -e

# Определяем активный backend (тот, который сейчас работает — либо blue, либо green)
ACTIVE=$(docker ps --filter "name=backend-" --format "{{.Names}}" | grep -E 'backend-(blue|green)' | head -n1)

if [[ "$ACTIVE" == *blue* ]]; then
  NEW="green"
  OLD="blue"
else
  NEW="blue"
  OLD="green"
fi

echo "🌀 Active backend: $ACTIVE"
echo "🔄 Deploying new version to: $NEW"

# Подтягиваем новый образ (если используется CI_REGISTRY)
docker compose pull backend-$NEW

# Останавливаем и удаляем старый backend-$NEW (если существует)
docker compose stop backend-$NEW || true
docker compose rm -f backend-$NEW || true

# Запускаем новый backend
docker compose up -d backend-$NEW

# Получаем имя контейнера по имени сервиса
CONTAINER_ID=$(docker ps --filter "name=backend-$NEW" --format "{{.ID}}" | head -n1)

if [ -z "$CONTAINER_ID" ]; then
  echo "❌ Не найден контейнер backend-$NEW"
  exit 1
fi

# Ждём пока контейнер станет healthy
echo "⏳ Waiting for $CONTAINER_ID to become healthy..."

for i in {1..30}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' "$CONTAINER_ID" 2>/dev/null || echo "not-found")
  if [ "$STATUS" == "healthy" ]; then
    echo "✅ $CONTAINER_ID is healthy!"
    break
  fi
  sleep 2
done

if [ "$STATUS" != "healthy" ]; then
  echo "❌ $CONTAINER_ID failed to become healthy. Aborting."
  docker logs "$CONTAINER_ID"
  exit 1
fi

# Останавливаем старый backend
echo "🧹 Stopping old backend: $OLD"
docker compose stop backend-$OLD || true
docker compose rm -f backend-$OLD || true

# Перезапускаем nginx-proxy (чтобы применились изменения)
echo "🔁 Restarting nginx-proxy..."
docker compose up -d nginx-proxy

echo "✅ Blue-Green deployment complete. Now serving from backend-$NEW"
