# Construire le JAR avec mvn clean package avant docker build.
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --chown=10001:10001 target/Product-service-*.jar /app/product.jar
USER 10001:10001
EXPOSE 8088
ENTRYPOINT ["java", "-jar", "/app/product.jar"]
