# syntax=docker/dockerfile:1.7
FROM maven:3.9.6-eclipse-temurin-17 AS build
WORKDIR /workspace
COPY pom.xml .
RUN mvn -q -e -DskipTests dependency:go-offline
COPY src ./src
RUN mvn -q -e -DskipTests clean package spring-boot:repackage \
 && ls -lh target \
 && jar xf target/demo-1.0.0.jar META-INF/MANIFEST.MF \
 && cat META-INF/MANIFEST.MF



# Use distroless for runtime
FROM gcr.io/distroless/java17:nonroot
WORKDIR /app
COPY --from=build /workspace/target/demo-1.0.0.jar /app/app.jar
USER nonroot
EXPOSE 8080
ENTRYPOINT ["/usr/bin/java", "-jar", "/app/app.jar"]
