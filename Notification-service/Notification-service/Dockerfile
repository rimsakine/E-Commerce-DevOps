FROM eclipse-temurin:17-jre-alpine
WORKDIR /app
RUN mkdir /app/data && chown 10001:10001 /app/data
COPY --chown=10001:10001 target/Notification-service-*.jar /app/service.jar
USER 10001:10001
EXPOSE 8083
ENTRYPOINT ["java", "-jar", "/app/service.jar"]
