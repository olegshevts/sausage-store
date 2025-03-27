#!/bin/bash

set -e

COMPOSE_FILE="/home/student/docker-compose.yml"
ENV_FILE="/home/student/sausage-store.env"

# Определяем активный и новый backend
ACTIVE=$(docker ps --filter "label=role=backend" --filter "label=active=true" --format '{{.Names}}' | head -n1)

if [[ "$ACTIVE" == *blue* ]]; then
  NEW="green"
  OLD="blue"
else
  NEW="blue"
  OLD="green"
fi

echo "🌀 Active backend: $ACTIVE"
echo "🔄 Deploying new version to: $NEW"

# Подтянуть новый образ (если обновился)
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" pull backend-$NEW

# Остановить и удалить старый NEW (на случай повторного запуска)
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" stop backend-$NEW || true
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" rm -f backend-$NEW || true

# Запустить новый backend
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d backend-$NEW

# Проверить, что контейнер запустился
CONTAINER_ID=$(docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps -q backend-$NEW)

if [[ -z "$CONTAINER_ID" ]]; then
  echo "❌ Failed to get container ID for backend-$NEW"
  docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps
  exit 1
fi

# Ожидание healthcheck
echo "⏳ Waiting for backend-$NEW to become healthy..."

for i in {1..30}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' "$CONTAINER_ID" || echo "none")
  echo "   ⏱️ Status: $STATUS"
  if [ "$STATUS" == "healthy" ]; then
    echo "✅ backend-$NEW is healthy!"
    break
  fi
  sleep 2
done

if [ "$STATUS" != "healthy" ]; then
  echo "❌ backend-$NEW failed to become healthy. Aborting."
  docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" logs backend-$NEW
  exit 1
fi

# Переключить трафик
echo "🔁 Switching traffic to backend-$NEW"

# Остановить старый backend
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" stop backend-$OLD || true
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" rm -f backend-$OLD || true

# Перезапустить nginx-proxy, чтобы обновились маршруты
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d nginx-proxy

echo "🎉 Blue-Green deployment complete. Now serving from backend-$NEW."
echo "🚀 Deployment finished successfully."
exit 0
