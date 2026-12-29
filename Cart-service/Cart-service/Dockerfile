# Construire le JAR avec mvn clean package avant docker build.
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --chown=10001:10001 target/Cart-service-*.jar /app/cart.jar
USER 10001:10001
EXPOSE 8082
ENTRYPOINT ["java", "-jar", "/app/cart.jar"]
