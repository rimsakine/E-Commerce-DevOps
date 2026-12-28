# Construire le JAR avec mvn clean package avant docker build.
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
COPY --chown=10001:10001 target/Payment-service-*.jar /app/payment.jar
USER 10001:10001
EXPOSE 8085
ENTRYPOINT ["java", "-jar", "/app/payment.jar"]
