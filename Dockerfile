# syntax=docker/dockerfile:1

# ---- Build: package everything into one fat jar ----
# Base images are pinned by digest (the tag is kept for readability); Dependabot bumps both together.
FROM virtuslab/scala-cli:1.20.0@sha256:a8dc8a8010c0ca0eeb9dc574a2cb94c3f05a0602a23e15fdb53b5efc9cff4878 AS build
WORKDIR /src
COPY project.scala ./
COPY src ./src
# --server=false: no Bloop compile server in a one-shot build (skips its download and startup).
RUN mkdir -p /out && scala-cli --power package . --server=false --assembly --main-class docsoc.run -o /out/docbot.jar

# ---- Runtime: just a JRE and the jar ----
FROM eclipse-temurin:25-jre@sha256:daac5882d913911e9e6a8636545b89fa774963a97a2f18f57825d288246ff15a
RUN useradd --system --no-create-home docbot
COPY --from=build /out/docbot.jar /app/docbot.jar
USER docbot
# The bot reads its token from DISCORD_TOKEN; pass it at `docker run` time.
ENTRYPOINT ["java", "-jar", "/app/docbot.jar"]
