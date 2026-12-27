#!/usr/bin/env bash
# Buduje obraz frontendu i publikuje go w GHCR.
set -euo pipefail

: "${NEXT_PUBLIC_WEBSITE_ENDPOINT_URL:?Ustaw zmienną repozytorium NEXT_PUBLIC_WEBSITE_ENDPOINT_URL}"
: "${NEXT_PUBLIC_API_ENDPOINT_URL:?Ustaw zmienną repozytorium NEXT_PUBLIC_API_ENDPOINT_URL}"
for url in "$NEXT_PUBLIC_WEBSITE_ENDPOINT_URL" "$NEXT_PUBLIC_API_ENDPOINT_URL"; do
  if [[ ! "$url" =~ ^https?://[^[:space:]]+$ ]]; then
    echo "::error::Publiczne adresy muszą być pełnymi adresami HTTP lub HTTPS."
    exit 1
  fi
done
case "$VPS_PLATFORM" in
  linux/amd64|linux/arm64) ;;
  *) echo "::error::VPS_PLATFORM musi mieć wartość linux/amd64 lub linux/arm64."; exit 1 ;;
esac

image="ghcr.io/${GITHUB_REPOSITORY,,}"
metadata="$RUNNER_TEMP/frontend-image.json"
export DOCKER_CONFIG
DOCKER_CONFIG="$(mktemp -d "$RUNNER_TEMP/frontend-docker.XXXXXX")"
trap 'rm -rf -- "$DOCKER_CONFIG"' EXIT
printf '%s' "$GHCR_TOKEN" | docker login ghcr.io --username "$GITHUB_ACTOR" --password-stdin
unset GHCR_TOKEN
docker buildx build --platform "$VPS_PLATFORM" --push \
  --tag "$image:$GITHUB_SHA" --metadata-file "$metadata" \
  --build-arg "NEXT_PUBLIC_WEBSITE_ENDPOINT_URL=$NEXT_PUBLIC_WEBSITE_ENDPOINT_URL" \
  --build-arg "NEXT_PUBLIC_API_ENDPOINT_URL=$NEXT_PUBLIC_API_ENDPOINT_URL" .
digest="$(jq -er '."containerimage.digest" | select(test("^sha256:[0-9a-f]{64}$"))' "$metadata")"
printf 'image=%s@%s\n' "$image" "$digest" >> "$GITHUB_OUTPUT"
