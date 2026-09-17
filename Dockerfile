FROM eclipse-temurin:21-jdk-jammy AS builder

WORKDIR /workspace
COPY . .
RUN sed -i 's/\r$//' gradlew \
    && cp ui/.env.example ui/.env \
    && chmod +x gradlew \
    && ./gradlew bootJar --no-daemon \
    && find build/libs -maxdepth 1 -name '*.jar' ! -name '*-plain.jar' -exec cp {} /tmp/example-app.jar \;

FROM eclipse-temurin:21-jre-alpine

COPY --from=builder /tmp/example-app.jar /opt/example-app-backend.jar
COPY docker/entrypoint.sh /opt/entrypoint.sh

RUN chmod +x /opt/entrypoint.sh

WORKDIR /opt

CMD ["/opt/entrypoint.sh"]

EXPOSE 8080
