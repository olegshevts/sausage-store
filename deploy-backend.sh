#!/bin/bash

set -e

COMPOSE_FILE="/home/student/docker-compose.yml"
ENV_FILE="/home/student/sausage-store.env"

echo "🔍 Определяем активный backend..."

# Определяем, какой backend сейчас активен (по DEFAULT_HOST)
ACTIVE_HOST=$(grep DEFAULT_HOST "$COMPOSE_FILE" | awk -F= '{print $2}' | tr -d '[:space:]')

if [[ "$ACTIVE_HOST" == "blue" ]]; then
  NEW="green"
  OLD="blue"
else
  NEW="blue"
  OLD="green"
fi

echo "🌀 Active backend: $ACTIVE_HOST"
echo "🔄 Deploying new version to: $NEW"

# Stop previous $NEW if running
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" stop backend-$NEW || true
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" rm -f backend-$NEW || true

# Pull and run new backend
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" pull backend-$NEW
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d backend-$NEW

# Получаем container ID
CONTAINER_ID=$(docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" ps -q backend-$NEW)

echo "⏳ Waiting for backend-$NEW to become healthy..."

for i in {1..30}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' "$CONTAINER_ID" 2>/dev/null || echo "none")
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

echo "🧹 Останавливаем старый backend: $OLD"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" stop backend-$OLD || true
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" rm -f backend-$OLD || true

echo "🔧 Обновляем DEFAULT_HOST на: $NEW"

# Обновляем DEFAULT_HOST в docker-compose.yml
sed -i "s/DEFAULT_HOST=$OLD/DEFAULT_HOST=$NEW/" "$COMPOSE_FILE"

echo "🔁 Перезапускаем nginx-proxy..."
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d nginx-proxy

echo "✅ Blue-Green Deployment завершён. Активный backend: $NEW"
