#! /bin/bash
set -xe

# Загружаем переменные из файла в окружение
if [ -f /home/student/sausage-store.env ]; then
    set -a
    source /home/student/sausage-store.env
    set +a
else
    echo "Ошибка: файл /home/student/sausage-store.env не найден!"
    exit 1
fi

# 🔹 Логинимся в Docker Registry
sudo docker login -u "${CI_REGISTRY_USER}" -p "${CI_REGISTRY_PASSWORD}" "${CI_REGISTRY}"

# Проверяем, что переменные загружены
echo "CI_REGISTRY_IMAGE=$CI_REGISTRY_IMAGE"
echo "VERSION=$VERSION"

# 🔹 Создаём сеть (если её ещё нет)
if ! docker network inspect sausage_network >/dev/null 2>&1; then
    sudo docker network create -d bridge sausage_network
fi

# 🔹 Останавливаем и удаляем старый контейнер (если запущен)
sudo docker rm -f sausage-backend || true

# 🔹 Запускаем контейнер с переменными из .env. Убрал --rm
sudo docker run -d --name sausage-backend \
     --env-file /home/student/sausage-store.env \
     --network=sausage_network \
     -p 8080:8080 \
     -e REPORT_PATH=/app/logs \
     $(echo "$CI_REGISTRY_IMAGE")/sausage-backend:$(echo "$VERSION")

#test