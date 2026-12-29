FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --chown=10001:10001 target/Gateway-service-*.jar /app/service.jar
USER 10001:10001
EXPOSE 8087
ENTRYPOINT ["java", "-jar", "/app/service.jar"]
