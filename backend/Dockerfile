FROM maven:3.9.3-eclipse-temurin-20-alpine as builder
ARG VERSION=${VERSION}
#ARG VERSION
WORKDIR /usr/src/app
COPY ./src ./src
COPY *.xml ./
RUN wget -O  YandexInternalRootCA.crt https://storage.yandexcloud.net/cloud-certs/CA.pem \
    && mvn versions:set -DnewVersion=${VERSION} && mvn package -Dmaven.test.skip=true


# шаг релиза
#FROM bellsoft/liberica-runtime-container:jre-17-slim-musl
FROM eclipse-temurin:17-jre-jammy
ARG VERSION=${VERSION}
WORKDIR /app

COPY --from=builder /usr/src/app/YandexInternalRootCA.crt .
RUN keytool -importcert -file YandexInternalRootCA.crt \
    -alias yandex -cacerts -storepass changeit -noprompt \
    && rm -rf YandexInternalRootCA.crt \
    && groupadd --system jaruser \
    && useradd --system --no-create-home --gid jaruser jaruser
COPY --chown=jaruser:jaruser \
     --from=builder /usr/src/app/target/sausage-store-${VERSION}.jar ./sausage-store.jar
EXPOSE 8080
USER jaruser
ENTRYPOINT ["java", "-Dserver.address=0.0.0.0", "-Dserver.port=8080", "-jar", "/app/sausage-store.jar"]
