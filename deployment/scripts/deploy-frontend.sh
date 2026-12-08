#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$PROJECT_DIR"

IMAGE="localhost/opsdesk-frontend:v1"
CONTAINER="opsdesk-frontend"
NETWORK="opsdesk-network"
PORT="8080"

echo "========== OPSDESK FRONTEND DEPLOYMENT =========="

if ! podman network exists "$NETWORK"; then
    echo "ERROR: $NETWORK network does not exist"
    exit 1
fi

echo "Building frontend image..."
podman build -t "$IMAGE" -f frontend/Containerfile ./frontend

if podman container exists "$CONTAINER"; then
    echo "Removing existing frontend container..."
    podman rm -f "$CONTAINER"
fi

echo "Starting frontend container..."

podman run -d \
    --name "$CONTAINER" \
    --network "$NETWORK" \
    -p "$PORT:80" \
    "$IMAGE"

echo "Checking frontend..."

for attempt in {1..15}; do
    if curl -fsS http://localhost:$PORT/ > /dev/null; then
        echo "Frontend deployment successful!"
        break
    fi

    if [[ "$attempt" -eq 15 ]]; then
        echo "ERROR: Frontend health check failed"
        podman logs "$CONTAINER"
        exit 1
    fi

    sleep 2
done

echo "========== FRONTEND STATUS =========="
podman ps --filter "name=$CONTAINER"

echo "Frontend: http://localhost:$PORT"
echo "======================================"
