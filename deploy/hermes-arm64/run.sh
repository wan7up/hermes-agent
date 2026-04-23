#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="${IMAGE_NAME:-ghcr.io/wan7up/hermes-arm64}"
IMAGE_TAG="${IMAGE_TAG:-latest-official-min}"
CONTAINER_NAME="${CONTAINER_NAME:-hermes-arm64}"
DATA_DIR="${DATA_DIR:-/storage/hermes}"
SSH_DIR="${SSH_DIR:-$DATA_DIR/ssh}"
GATEWAY_PORT="${GATEWAY_PORT:-8642}"
DASHBOARD_PORT="${DASHBOARD_PORT:-9119}"

mkdir -p "$DATA_DIR" "$SSH_DIR"

exec docker run -d \
  --name "$CONTAINER_NAME" \
  --restart unless-stopped \
  --add-host host.docker.internal:host-gateway \
  -p "$GATEWAY_PORT:8642" \
  -p "$DASHBOARD_PORT:9119" \
  -e HERMES_HOME=/data \
  -e TERMINAL_SSH_HOST="${TERMINAL_SSH_HOST:-host.docker.internal}" \
  -e TERMINAL_SSH_USER="${TERMINAL_SSH_USER:-root}" \
  -e TERMINAL_SSH_PORT="${TERMINAL_SSH_PORT:-22}" \
  -e TERMINAL_SSH_KEY="${TERMINAL_SSH_KEY:-/data/ssh/id_ed25519}" \
  -v "$DATA_DIR:/data" \
  -v "$SSH_DIR:/data/ssh:ro" \
  --shm-size="${SHM_SIZE:-1g}" \
  "$IMAGE_NAME:$IMAGE_TAG" gateway run
