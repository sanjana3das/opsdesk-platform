#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
cd "$PROJECT_DIR"

IMAGE="localhost/opsdesk-backend:v1"
CONTAINER="opsdesk-backend"
NETWORK="opsdesk-network"
PORT="8000"

echo "========== OPSDESK BACKEND DEPLOYMENT =========="

# Check required files
if [[ ! -f .env ]]; then
    echo "ERROR: .env file not found"
    exit 1
fi

if [[ ! -f backend/Containerfile ]]; then
    echo "ERROR: Backend Containerfile not found"
    exit 1
fi

# Check Podman network
if ! podman network exists "$NETWORK"; then
    echo "ERROR: $NETWORK network does not exist"
    exit 1
fi

# Build backend image
echo "Building backend image..."
podman build -t "$IMAGE" -f backend/Containerfile ./backend

# Remove old backend container if present
if podman container exists "$CONTAINER"; then
    echo "Removing existing backend container..."
    podman rm -f "$CONTAINER"
fi

# Deploy backend container
echo "Starting backend container..."

podman run -d \
    --name "$CONTAINER" \
    --network "$NETWORK" \
    --env-file .env \
    -e POSTGRES_HOST=postgres \
    -p "$PORT:8000" \
    "$IMAGE"

# Verify backend health
echo "Waiting for backend..."

for attempt in {1..20}; do
    if curl -fsS http://localhost:8000/api/health; then
        echo
        echo "Backend deployment successful!"
        break
    fi

    if [[ "$attempt" -eq 20 ]]; then
        echo "ERROR: Backend health check failed"
        podman logs "$CONTAINER"
        exit 1
    fi

    sleep 2
done

echo "========== BACKEND STATUS =========="
podman ps --filter "name=$CONTAINER"

echo "Swagger documentation: http://localhost:8000/docs"
