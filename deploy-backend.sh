#!/bin/bash

set -e

ENV_FILE="--env-file /home/student/sausage-store.env"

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
docker compose $ENV_FILE pull backend-$NEW

# Stop previous $NEW if running
docker compose $ENV_FILE stop backend-$NEW || true
docker compose $ENV_FILE rm -f backend-$NEW || true

# Run the new backend
docker compose $ENV_FILE up -d backend-$NEW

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
  docker compose $ENV_FILE logs backend-$NEW
  exit 1
fi

# Switch traffic by relabeling
echo "🔁 Switching traffic to backend-$NEW"

# Recreate nginx-proxy to apply label changes
docker compose $ENV_FILE stop backend-$OLD
docker compose $ENV_FILE rm -f backend-$OLD

docker compose $ENV_FILE up -d nginx-proxy

echo "✅ Blue-Green deployment complete. Now serving from backend-$NEW."
