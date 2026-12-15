# Stage 1: Build
FROM maven:3.9.9-eclipse-temurin-21 AS build

WORKDIR /build

COPY pom.xml .
COPY src ./src

RUN mvn --batch-mode clean package dependency:copy-dependencies -DincludeScope=runtime

# Stage 2: Runtime
FROM eclipse-temurin:21-jre

WORKDIR /app

COPY --from=build /build/target/classes ./classes
COPY --from=build /build/target/dependency ./lib

RUN mkdir -p /app/data

ENTRYPOINT ["java", "-cp", "/app/classes:/app/lib/*", "ru.urlshortener.Main"]
