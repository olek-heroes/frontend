# syntax=docker/dockerfile:1

FROM oven/bun:1.4.0@sha256:5ff609364c049b54eb0ff560ec96319729a972078ef2c755d758f0c6ef89c2d6 AS bun
# The shared base is an intermediate stage. The runner declares the OCI labels.
# hadolint ignore=DL3049
FROM node:22.22.1-bookworm-slim@sha256:4f77a690f2f8946ab16fe1e791a3ac0667ae1c3575c3e4d0d4589e9ed5bfaf3d AS node-base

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

USER node
EXPOSE 3000/tcp
CMD ["node", "frontend/server.js"]
