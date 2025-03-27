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
docker compose --env-file "$ENV_FILE" -f "$COMPOSE_FILE" up -d backend-$NEW --remove-orphans

# Найдём имя контейнера по сервису
CONTAINER_ID=$(docker ps --filter "name=backend-$NEW" --format "{{.ID}}" | head -n1)
echo "DEBUG: CONTAINER_ID=$CONTAINER_ID"

if [ -z "$CONTAINER_ID" ]; then
  echo "❌ Не удалось найти контейнер для backend-$NEW"
  exit 1
fi

# Ждём, пока healthcheck станет healthy
echo "⏳ Ожидание, пока $CONTAINER_ID станет healthy..."

for i in {1..30}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' "$CONTAINER_ID" 2>/dev/null || echo "not-found")
  if [ "$STATUS" == "healthy" ]; then
    echo "✅ Контейнер $CONTAINER_ID здоров!"
    break
  fi
  sleep 2
done

if [ "$STATUS" != "healthy" ]; then
  echo "❌ Контейнер $CONTAINER_ID не стал healthy. Прерываем деплой."
  #docker logs "$CONTAINER_ID"
  echo "❌ Контейнер $CONTAINER_ID не стал healthy. Прерываем деплой."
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
