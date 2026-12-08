#!/bin/bash

set -Eeuo pipefail

BACKEND="opsdesk-backend"
DATABASE="opsdesk-postgres"
API="http://localhost:8000"

echo "========== OPSDESK BACKEND VERIFICATION =========="

# Check backend container
echo
echo "[1] Checking backend container..."

if [[ "$(podman inspect -f '{{.State.Running}}' "$BACKEND")" != "true" ]]; then
    echo "ERROR: Backend container is not running"
    exit 1
fi

echo "Backend container is running."

# Check PostgreSQL container
echo
echo "[2] Checking PostgreSQL container..."

if [[ "$(podman inspect -f '{{.State.Running}}' "$DATABASE")" != "true" ]]; then
    echo "ERROR: PostgreSQL container is not running"
    exit 1
fi

echo "PostgreSQL container is running."

# Check backend health endpoint
echo
echo "[3] Checking backend health..."

curl -fsS "$API/api/health"
echo

# Check database connectivity through API
echo
echo "[4] Checking PostgreSQL connectivity through incidents API..."

curl -fsS "$API/api/incidents/"
echo

echo
echo "========== VERIFICATION SUCCESSFUL =========="
