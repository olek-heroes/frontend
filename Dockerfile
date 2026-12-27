# syntax=docker/dockerfile:1

FROM oven/bun:1.5.0@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 AS bun
# The shared base is an intermediate stage. The runner declares the OCI labels.
# hadolint ignore=DL3049
FROM node:26.15.1-bookworm-slim@sha256:91800df00693b328158b9ed5ed77eb28d63afdba500fed37789eed57dc17e214 AS node-base

FROM node-base AS builder
WORKDIR /workspace/frontend

COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY . .
ARG NEXT_PUBLIC_WEBSITE_ENDPOINT_URL=http://localhost:3000
ARG NEXT_PUBLIC_API_ENDPOINT_URL=http://localhost:3001
ENV NEXT_TELEMETRY_DISABLED=1
RUN bun run build

FROM node-base AS runner
LABEL org.opencontainers.image.title="EnerShift Frontend" \
      org.opencontainers.image.description="Aplikacja webowa dla projektu na konkurs HackHeroes." \
      org.opencontainers.image.version="0.0.0" \
      org.opencontainers.image.authors="Oliwier Perzyński" \
      org.opencontainers.image.licenses="NOASSERTION" \
      org.opencontainers.image.url="https://github.com/olek-heroes/frontend" \
      org.opencontainers.image.documentation="https://github.com/olek-heroes/frontend#docker" \
      org.opencontainers.image.source="https://github.com/olek-heroes/frontend"

WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    HOSTNAME=0.0.0.0 \
    PORT=3000

COPY --from=builder /workspace/frontend/.next/standalone/ ./
COPY --from=builder /workspace/frontend/.next/static/ ./frontend/.next/static/
COPY --from=builder /workspace/frontend/public/ ./frontend/public/
RUN mkdir -p frontend/.next/cache && chown node:node frontend/.next/cache

USER 1000:1000
EXPOSE 3000/tcp
CMD ["node", "frontend/server.js"]
