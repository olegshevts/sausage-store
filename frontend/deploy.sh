#! /bin/bash
set -xe

# Обновляем конфигурацию Nginx для работы с файлами фронтенда
#sudo cp -rf sausage-store.conf /etc/nginx/sites-enabled/sausage-store.conf
#sudo chown www-data:www-data /etc/nginx/sites-enabled/sausage-store.conf

#sudo cp -rf sausage-store-frontend.service /etc/systemd/system/sausage-store-frontend.service
#sudo chown frontend:frontend /etc/systemd/system/sausage-store-frontend.service

#sudo useradd --no-create-home --home-dir /var/www-data/ --shell /sbin/nologin frontend
#sudo chown -R frontend:frontend /var/www-data


# Удаляем старый архив
#sudo rm -rf /home/student/sausage-store-front.tar.gz

# Скачиваем новую версию фронтенда
#cd /home/student
#curl -u ${NEXUS_REPO_USER}:${NEXUS_REPO_PASS} -o sausage-store-front.tar.gz ${NEXUS_REPO_URL}/repository/${NEXUS_REPO_FRONTEND_NAME}/${VERSION}/sausage-store-${VERSION}.tar.gz

#sudo rm -rf /home/student/frontend
#tar -zxf ./sausage-store-front.tar.gz ||true
#sudo chown -R www-data:www-data ./frontend
#sudo mkdir -p /var/www-data/dist/frontend
#sudo cp -rf ./frontend/* /var/www-data/dist/frontend

# Перезапускаем фронт
#sudo setcap CAP_NET_BIND_SERVICE=+eip /usr/bin/node
#sudo systemctl daemon-reload
#sudo systemctl enable sausage-store-frontend 
#sudo systemctl start sausage-store-frontend --now
#sudo systemctl enable nginx
#sudo systemctl restart nginx

sudo docker login -u ${CI_REGISTRY_USER} -p ${CI_REGISTRY_PASSWORD} ${CI_REGISTRY}
sudo docker network create -d bridge sausage_network || true
sudo docker rm -f sausage-frontend || true
sudo docker run --rm -d --name sausage-frontend \
     --env-file sausage-store.env \
     --env SPRING_DATASOURCE_URL="${SPRING_DATASOURCE_URL}" \
     --env SPRING_DATASOURCE_USERNAME="${SPRING_DATASOURCE_USERNAME}" \
     --env SPRING_DATASOURCE_PASSWORD="${SPRING_DATASOURCE_PASSWORD}" \
     --env SPRING_DATA_MONGODB_URI="${SPRING_DATA_MONGODB_URI}" \
     -v "$(pwd)/default.conf:/etc/nginx/conf.d/default.conf" \
     --restart=on-failure:10 \
     --network=sausage_network \
     -p 80:80 \
     "${CI_REGISTRY_IMAGE}"/sausage-frontend:${VERSION}