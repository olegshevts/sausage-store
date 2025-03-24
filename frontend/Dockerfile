# build
FROM node:16.20.0-alpine3.18 as builder
WORKDIR /usr/src/app
COPY . .
RUN npm install
RUN npm run build

#FROM nginx:stable-alpine3.17-slim
#WORKDIR /app
#COPY default.conf /etc/nginx/conf.d/default.conf
#COPY --from=builder /usr/src/app/dist/frontend /usr/share/nginx/html
#EXPOSE 80

FROM nginxproxy/nginx-proxy:1.5
COPY --from=builder /usr/src/app/dist/frontend /usr/share/nginx/html
