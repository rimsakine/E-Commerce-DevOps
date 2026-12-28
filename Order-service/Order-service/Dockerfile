# Construire le JAR avec mvn clean package avant docker build.
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --chown=10001:10001 target/Order-service-*.jar /app/order.jar
USER 10001:10001
EXPOSE 8089
ENTRYPOINT ["java", "-jar", "/app/order.jar"]
