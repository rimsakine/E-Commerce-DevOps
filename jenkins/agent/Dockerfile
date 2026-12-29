# Les étapes sources fournissent les outils sans installer de paquets au démarrage.
FROM maven:3.9-eclipse-temurin-17 AS java_build
FROM node:22-bookworm-slim AS node_build

# Jenkins Remoting conserve le Java 21 de l'image officielle.
FROM jenkins/inbound-agent:jdk21
COPY --from=java_build /opt/java/openjdk/ /opt/jdk17/
COPY --from=java_build /usr/share/maven/ /usr/share/maven/
COPY --from=node_build /usr/local/bin/node /usr/local/bin/node
COPY --from=node_build /usr/local/lib/node_modules/npm/ /usr/local/lib/node_modules/npm/

# Le pipeline sélectionnera JAVA_HOME=$JDK17_HOME uniquement pour les étapes Maven.
ENV JDK17_HOME=/opt/jdk17 MAVEN_HOME=/usr/share/maven
ENV PATH="/usr/share/maven/bin:${PATH}"
USER root
RUN ln -s /usr/local/lib/node_modules/npm/bin/npm-cli.js /usr/local/bin/npm \
 && ln -s /usr/local/lib/node_modules/npm/bin/npx-cli.js /usr/local/bin/npx
USER jenkins
RUN java -version && git --version && JAVA_HOME="$JDK17_HOME" mvn -version \
 && node --version && npm --version && npx --version
