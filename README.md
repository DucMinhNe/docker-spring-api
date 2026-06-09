# spring-api

A minimal, production-shaped **Java 21 + Spring Boot 3.3** REST API in a small, non-root, multi-arch Docker image.

## Quick start

```bash
docker pull minhle202/spring-api

docker run --rm -p 8080:8080 minhle202/spring-api
```

Then:

```bash
curl http://localhost:8080/                       # service info
curl "http://localhost:8080/api/hello?name=Minh"  # greeting
curl http://localhost:8080/actuator/health        # health probe
```

## Endpoints

| Method | Path                     | Description                                   |
| ------ | ------------------------ | --------------------------------------------- |
| GET    | `/`                      | Service info (name, version, endpoint map)    |
| GET    | `/api/hello?name=`       | Greeting; `name` defaults to `World`          |
| GET    | `/actuator/health`       | Spring Boot Actuator health (`{"status":"UP"}`) |

Example responses:

```jsonc
// GET /
{ "service": "spring-api", "status": "ok", "version": "1.0.0",
  "endpoints": { "greeting": "/api/hello?name=World", "health": "/actuator/health" },
  "timestamp": "2026-06-06T12:00:00Z" }

// GET /api/hello?name=Minh
{ "message": "Hello, Minh!", "timestamp": "2026-06-06T12:00:00Z" }
```

## What's inside

- **Java 21** (Eclipse Temurin) + **Spring Boot 3.3** (`spring-boot-starter-web`, `spring-boot-starter-actuator`).
- **Multi-stage Dockerfile**: the build stage uses the bundled **Maven Wrapper** (no local Maven needed) to produce a Spring Boot *layered* jar; layers are extracted and copied into a slim **`eclipse-temurin:21-jre-alpine`** runtime for better cache reuse.
- Runs as a **non-root** user (`spring`), with a built-in **HEALTHCHECK** against `/actuator/health`.
- Pinned base images, `.dockerignore`, and **no architecture-specific binaries** — builds cleanly for `linux/amd64` and `linux/arm64`.

## Ports & environment

| Variable      | Default | Description                                   |
| ------------- | ------- | --------------------------------------------- |
| `SERVER_PORT` | `8080`  | HTTP port the app listens on (also `EXPOSE`d) |
| `JAVA_OPTS`   | _empty_ | Extra JVM flags, e.g. `-Xmx256m`              |

```bash
docker run --rm -p 9090:9090 \
  -e SERVER_PORT=9090 \
  -e JAVA_OPTS="-Xmx256m" \
  minhle202/spring-api
```

## Build it yourself

Multi-arch build (requires Docker Buildx):

```bash
docker buildx build --platform linux/amd64,linux/arm64 \
  -t minhle202/spring-api:latest --push .
```

Single-arch local build:

```bash
docker build -t spring-api:local .
docker run --rm -p 8080:8080 spring-api:local
```

## Run / develop locally (without Docker)

```bash
./mvnw spring-boot:run     # start on http://localhost:8080
./mvnw test                # run the tests
./mvnw clean package       # build the jar into target/
```

## How to extend

- Add endpoints by creating more `@RestController` classes under `src/main/java/com/ducminhne/api`.
- Expose more actuator endpoints via `management.endpoints.web.exposure.include` in `src/main/resources/application.properties`.
- Add dependencies in `pom.xml`; the layered-jar setup keeps Docker rebuilds fast.

## License

[MIT](LICENSE) © Lê Đức Minh
