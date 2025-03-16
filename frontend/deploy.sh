#! /bin/bash
set -xe

# Загружаем переменные из файла в окружение
if [ -f /home/student/sausage-frontend.env ]; then
    set -a
    source /home/student/sausage-frontend.env
    set +a
else
    echo "Ошибка: файл /home/student/sausage-frontend.env не найден!"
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
sudo docker rm -f sausage-frontend || true

# 🔹 Запускаем контейнер с переменными из .env. Убрал --rm
sudo docker run -d --name sausage-frontend \
     --env-file /home/student/sausage-frontend.env \
     --network=sausage_network \
     -v "/home/student/default.conf:/etc/nginx/conf.d/default.conf" \
     -p 80:80 \
     $(echo "$CI_REGISTRY_IMAGE")/sausage-frontend:$(echo "$VERSION")

#--restart=on-failure:10 \