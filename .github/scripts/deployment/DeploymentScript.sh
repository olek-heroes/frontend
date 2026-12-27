#!/usr/bin/env bash
# Uruchamia usługę frontendową na VPS za pomocą Docker Compose.
set -euo pipefail

cd "./Projects/Enershift"
docker compose -f docker-compose.frontend.yaml up -d
