#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCKERFILE="${DOCKERFILE:-$SCRIPT_DIR/Dockerfile}"
CONTEXT_DIR="${CONTEXT_DIR:-$SCRIPT_DIR/../..}"
IMAGE_NAME="${IMAGE_NAME:-hermes-arm64}"
IMAGE_TAG="${IMAGE_TAG:-local}"
PLATFORM="${PLATFORM:-linux/arm64/v8}"
PUSH="${PUSH:-0}"
LOAD="${LOAD:-1}"
BASE_IMAGE="${BASE_IMAGE:-nousresearch/hermes-agent:latest}"

OUTPUT_ARGS=()
if [[ "$PUSH" == "1" ]]; then
  OUTPUT_ARGS+=(--push)
elif [[ "$LOAD" == "1" ]]; then
  OUTPUT_ARGS+=(--load)
fi

exec docker buildx build \
  --platform "$PLATFORM" \
  --build-arg "BASE_IMAGE=$BASE_IMAGE" \
  -f "$DOCKERFILE" \
  -t "$IMAGE_NAME:$IMAGE_TAG" \
  "${OUTPUT_ARGS[@]}" \
  "$CONTEXT_DIR"
