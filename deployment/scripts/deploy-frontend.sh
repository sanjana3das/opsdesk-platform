#!/bin/bash

set -e

IMAGE="opsdesk-frontend:v1"
CONTAINER="opsdesk-frontend"
PORT="8080"

echo "=================================="
echo " Deploying OpsDesk Frontend"
echo "=================================="

echo "[1/4] Removing old container..."

podman rm -f "$CONTAINER" 2>/dev/null || true

echo "[2/4] Building latest frontend image..."

podman build -t "$IMAGE" ./frontend

echo "[3/4] Starting frontend container..."

podman run -d \
    --name "$CONTAINER" \
    -p "$PORT:80" \
    "$IMAGE"

echo "[4/4] Checking container status..."

podman ps --filter "name=$CONTAINER"

echo "=================================="
echo " Deployment completed!"
echo " URL: http://localhost:$PORT"
echo "=================================="
