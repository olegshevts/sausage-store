# build
FROM node:16.20.0-alpine3.18 as builder
WORKDIR /usr/src/app
COPY . .
RUN npm install
RUN npm run build

#FROM nginx:stable-alpine3.17-slim
#FROM nginxproxy/nginx-proxy:1.5
#WORKDIR /app
#COPY nginx.tmpl ./nginx.tmpl
#COPY --from=builder /usr/src/app/dist/frontend/. /usr/share/nginx/html/
#EXPOSE 80

FROM nginx:latest
WORKDIR /app
COPY nginx.tmpl ./nginx.tmpl
COPY --from=builder /usr/src/app/dist/frontend/. /usr/share/nginx/html/
EXPOSE 8080

