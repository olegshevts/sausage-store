#! /bin/bash
set -xe

# 🔹 Загружаем переменные из .env файла
if [ -f /home/${DEPLOY_USER}/sausage-store.env ]; then
    export $(grep -v '^#' /home/${DEPLOY_USER}/sausage-store.env | xargs)
fi

# 🔹 Логинимся в Docker Registry
sudo docker login -u "${CI_REGISTRY_USER}" -p "${CI_REGISTRY_PASSWORD}" "${CI_REGISTRY}"

# 🔹 Создаём сеть (если её ещё нет)
if ! docker network inspect sausage_network >/dev/null 2>&1; then
    sudo docker network create -d bridge sausage_network
fi

# 🔹 Останавливаем и удаляем старый контейнер (если запущен)
sudo docker rm -f sausage-backend || true

# 🔹 Запускаем контейнер с переменными из .env
sudo docker run --rm -d --name sausage-backend \
     --env SPRING_DATASOURCE_URL="${SPRING_DATASOURCE_URL}" \
     --env SPRING_DATASOURCE_USERNAME="${SPRING_DATASOURCE_USERNAME}" \
     --env SPRING_DATASOURCE_PASSWORD="${SPRING_DATASOURCE_PASSWORD}" \
     --env SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
     --network=sausage_network \
     "${CI_REGISTRY_IMAGE}"/sausage-backend:${VERSION}