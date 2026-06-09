# syntax=docker/dockerfile:1

###############################################################################
# Stage 1 — Build the application jar with the Maven wrapper (no local Maven)
###############################################################################
FROM eclipse-temurin:21-jdk-alpine AS build
WORKDIR /workspace

# Copy the Maven wrapper first and resolve dependencies so this layer is
# cached across source-only changes.
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN ./mvnw -B -q dependency:go-offline

# Build the (layered) jar.
COPY src/ src/
RUN ./mvnw -B -q clean package -DskipTests

###############################################################################
# Stage 2 — Extract Spring Boot layers for better runtime-image caching
###############################################################################
FROM eclipse-temurin:21-jdk-alpine AS layers
WORKDIR /layers
COPY --from=build /workspace/target/*.jar app.jar
# Extracts each layer into ./app/<layer>/ and a runnable ./app/ launcher layout.
RUN java -Djarmode=tools -jar app.jar extract --layers --launcher --destination extracted

###############################################################################
# Stage 3 — Minimal, non-root runtime image
###############################################################################
FROM eclipse-temurin:21-jre-alpine AS runtime

# wget (busybox) is used by the HEALTHCHECK and ships with alpine.
# Create an unprivileged user to run the app.
RUN addgroup -S spring && adduser -S spring -G spring

WORKDIR /app

# Copy the extracted layers in order of change frequency (least -> most).
COPY --from=layers --chown=spring:spring /layers/extracted/dependencies/ ./
COPY --from=layers --chown=spring:spring /layers/extracted/spring-boot-loader/ ./
COPY --from=layers --chown=spring:spring /layers/extracted/snapshot-dependencies/ ./
COPY --from=layers --chown=spring:spring /layers/extracted/application/ ./

USER spring:spring

EXPOSE 8080

ENV JAVA_OPTS="" \
    SERVER_PORT=8080

HEALTHCHECK --interval=30s --timeout=3s --start-period=40s --retries=3 \
    CMD wget -qO- "http://127.0.0.1:${SERVER_PORT}/actuator/health" | grep -q '"status":"UP"' || exit 1

ENTRYPOINT ["sh", "-c", "exec java $JAVA_OPTS org.springframework.boot.loader.launch.JarLauncher"]
