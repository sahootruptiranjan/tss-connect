# Stage 1: Build the WAR file with Maven (Java 8)
FROM maven:3.8.8-eclipse-temurin-8 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

# Stage 2: Run the WAR file on Payara Server (GlassFish 5 compatible)
FROM payara/server-full:5.2022.5-jdk8
COPY --from=build /app/target/tss-connect.war ${DEPLOY_DIR}/ROOT.war
