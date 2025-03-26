#!/bin/bash

set -e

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

# Pull new image (если нужно)
docker compose pull --env-file /home/${DEV_USER}/sausage-store.env backend-$NEW

# Stop previous $NEW if running
docker compose stop --env-file /home/${DEV_USER}/sausage-store.env backend-$NEW || true
docker compose rm -f backend-$NEW || true

# Run the new backend
docker compose up -d --env-file /home/${DEV_USER}/sausage-store.env backend-$NEW

# Wait for healthcheck to pass (timeout 60s)
echo "⏳ Waiting for backend-$NEW to become healthy..."

for i in {1..30}; do
  STATUS=$(docker inspect --format='{{.State.Health.Status}}' sausage-store-backend-$NEW || echo "none")
  if [ "$STATUS" == "healthy" ]; then
    echo "✅ backend-$NEW is healthy!"
    break
  fi
  sleep 2
done

if [ "$STATUS" != "healthy" ]; then
  echo "❌ backend-$NEW failed to become healthy. Aborting."
  docker compose logs backend-$NEW
  exit 1
fi

# Switch traffic by relabeling
echo "🔁 Switching traffic to backend-$NEW"

# Recreate nginx-proxy to apply label changes
docker compose stop --env-file /home/${DEV_USER}/sausage-store.env backend-$OLD
docker compose rm -f backend-$OLD

docker compose up -d --env-file /home/${DEV_USER}/sausage-store.env  nginx-proxy

echo "✅ Blue-Green deployment complete. Now serving from backend-$NEW."
