# syntax=docker/dockerfile:1

FROM --platform=$BUILDPLATFORM ghcr.io/openasy/base-build:0.1.0 AS build
COPY . .
RUN --mount=type=cache,target=/root/.npm openasy-build runner

# Node runs the TypeScript sources directly; only production dependencies are copied. uptime probes nothing itself: it
# serves the runner script that does, from a CI cron or another machine (ADR 0047).
FROM ghcr.io/openasy/base:0.1.0
COPY --from=build /out /
# Everything that is written goes to /data, so the root filesystem can be read-only (ADR 0022).
ENV UPTIME_DB=/data/uptime.db
VOLUME /data
EXPOSE 8080
