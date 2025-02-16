#! /bin/bash
set -xe

# 🔹 Загружаем переменные из .env файла
if [ -f /home/student/sausage-store.env ]; then
    export $(grep -v '^#' /home/student/sausage-store.env | xargs)
fi

set -a
source /home/student/sausage-store.env
set +a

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
     --env-file /home/student/sausage-store.env \
     --network=sausage_network \
     $(echo "$CI_REGISTRY_IMAGE")/sausage-backend:$(echo "$VERSION")