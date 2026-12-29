FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --chown=10001:10001 target/Discovery-service-*.jar /app/service.jar
USER 10001:10001
EXPOSE 8761
ENTRYPOINT ["java", "-jar", "/app/service.jar"]
