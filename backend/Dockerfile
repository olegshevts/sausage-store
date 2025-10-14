FROM maven:3.9.3-eclipse-temurin-20-alpine as builder
ARG VERSION=${VERSION}

WORKDIR /usr/src/app
COPY ./src ./src
COPY *.xml ./

#RUN wget -O  YandexInternalRootCA.crt https://storage.yandexcloud.net/cloud-certs/CA.pem \
#    && mvn versions:set -DnewVersion=${VERSION} && mvn package -Dmaven.test.skip=true
RUN wget -O  YandexInternalRootCA.crt https://storage.yandexcloud.net/cloud-certs/CA.pem \
    && mvn versions:set -DnewVersion=${VERSION} && mvn -B clean package spring-boot:repackage -DskipTests

# шаг релиза
#FROM bellsoft/liberica-runtime-container:jre-17-slim-musl
FROM eclipse-temurin:17-jre-jammy
ARG VERSION=${VERSION}
WORKDIR /app
COPY ./root.crt /app/root.crt
COPY --from=builder /usr/src/app/YandexInternalRootCA.crt .
#RUN keytool -importcert -file YandexInternalRootCA.crt \
#    -alias yandex -cacerts -storepass changeit -noprompt \
#    && rm -rf YandexInternalRootCA.crt \
#    && addgroup --system jaruser \
#    && adduser -S -s /bin/false -G jaruser jaruser -D -H
RUN keytool -importcert -file YandexInternalRootCA.crt \
    -alias yandex -cacerts -storepass changeit -noprompt \
    && rm -rf YandexInternalRootCA.crt \
    && groupadd --system jaruser \
    && useradd --system --no-create-home --gid jaruser jaruser \
    && apt-get update && apt-get install -y wget iputils-ping net-tools curl unzip \
    && rm -rf /var/lib/apt/lists/*
# Попытка впихнуть сертификат для PostgresSQL
RUN keytool -importcert -cacerts -storepass changeit -noprompt \
    -file /app/root.crt \
    -alias yandex \
    -keystore $JAVA_HOME/lib/security/cacerts \
    && rm -f /app/root.crt
    
#COPY --chown=jaruser:jaruser \
#     --from=builder /usr/src/app/target/sausage-store-${VERSION}.jar ./sausage-store.jar
COPY --chown=jaruser:jaruser \
     --from=builder /usr/src/app/target/sausage-store-${VERSION}.jar ./sausage-store.jar 

RUN chown jaruser:jaruser  sausage-store.jar

EXPOSE 8080
USER jaruser

# Добавляем healthcheck
#HEALTHCHECK CMD curl --fail -s http://localhost:8080/actuator/health || exit 1

HEALTHCHECK CMD wget --quiet --spider --tries=1 http://localhost:8080/actuator/health || exit 1


#ENTRYPOINT - для Docker Compose
#ENTRYPOINT ["java", "-Dmyserver.bindPort=8080", "-jar", "/app/sausage-store.jar"]
#ENTRYPOINT - для K8s 
ENTRYPOINT ["java", "-Dserver.address=0.0.0.0", "-Dserver.port=8080", "-jar", "/app/sausage-store.jar"]