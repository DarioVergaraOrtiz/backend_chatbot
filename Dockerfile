# Stage 1: Build the application
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app

# Copy Gradle wrapper and build files first (for Docker cache)
COPY gradlew gradlew
COPY gradle/ gradle/
COPY build.gradle settings.gradle ./
RUN chmod +x gradlew

# Download dependencies (cached layer)
RUN ./gradlew dependencies --no-daemon || true

# Copy source code
COPY src/ src/

# Build the JAR (skip tests for faster deploy)
RUN ./gradlew bootJar --no-daemon

# Stage 2: Production image (lightweight)
FROM eclipse-temurin:21-jre
WORKDIR /app

COPY --from=build /app/build/libs/*.jar app.jar

# Render sets the PORT env variable
EXPOSE ${PORT:-8080}

ENTRYPOINT ["java", "-jar", "app.jar"]
