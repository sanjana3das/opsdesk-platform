
#!/usr/bin/env bash

set -Eeuo pipefail

# ----------------------------------------
# OpsDesk Infrastructure Automation
# ----------------------------------------

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ENV_FILE="$PROJECT_DIR/.env"

NETWORK="opsdesk-network"
VOLUME="opsdesk-db-data"
CONTAINER="opsdesk-postgres"
IMAGE="postgres:16-alpine"
DB_HOST="postgres"

echo "=========================================="
echo " OpsDesk Infrastructure Setup"
echo "=========================================="

# 1. Check Podman

echo "[1/8] Checking Podman..."

if ! command -v podman >/dev/null 2>&1; then
    echo "ERROR: Podman is not installed."
    exit 1
fi

podman --version

if ! podman info >/dev/null 2>&1; then
    echo "ERROR: Podman is not accessible."
    exit 1
fi

# 2. Load environment configuration

echo "[2/8] Loading database configuration..."

if [[ ! -f "$ENV_FILE" ]]; then
    echo "ERROR: .env file not found."
    echo "Create it using .env.example first."
    exit 1
fi

# .env is a trusted local shell configuration file.
set -a
source "$ENV_FILE"
set +a

: "${POSTGRES_DB:?POSTGRES_DB is missing in .env}"
: "${POSTGRES_USER:?POSTGRES_USER is missing in .env}"
: "${POSTGRES_PASSWORD:?POSTGRES_PASSWORD is missing in .env}"

echo "Database configuration loaded."

# 3. Create custom network

echo "[3/8] Checking Podman network..."

if podman network exists "$NETWORK"; then
    echo "Network already exists: $NETWORK"
else
    podman network create "$NETWORK"
    echo "Network created: $NETWORK"
fi

NETWORK_DRIVER="$(podman network inspect "$NETWORK" --format '{{.Driver}}')"
NETWORK_DNS="$(podman network inspect "$NETWORK" --format '{{.DNSEnabled}}')"

echo "Network driver: $NETWORK_DRIVER"
echo "DNS enabled: $NETWORK_DNS"

if [[ "$NETWORK_DRIVER" != "bridge" ]]; then
    echo "ERROR: Expected bridge network."
    exit 1
fi

if [[ "$NETWORK_DNS" != "true" ]]; then
    echo "ERROR: Network DNS is not enabled."
    exit 1
fi

# 4. Create persistent volume

echo "[4/8] Checking database volume..."

if podman volume exists "$VOLUME"; then
    echo "Volume already exists: $VOLUME"
else
    podman volume create "$VOLUME"
    echo "Volume created: $VOLUME"
fi

# 5. Pull PostgreSQL image

echo "[5/8] Checking PostgreSQL image..."

if podman image exists "$IMAGE"; then
    echo "Image already available: $IMAGE"
else
    podman pull "$IMAGE"
fi

# 6. Deploy or start PostgreSQL

echo "[6/8] Checking PostgreSQL container..."

if podman container exists "$CONTAINER"; then

    echo "Existing container found."

    RUNNING="$(podman inspect "$CONTAINER" --format '{{.State.Running}}')"

    if [[ "$RUNNING" != "true" ]]; then
        echo "Starting existing container..."
        podman start "$CONTAINER"
    else
        echo "Container is already running."
    fi

else

    echo "Creating PostgreSQL container..."

    podman run -d \
        --name "$CONTAINER" \
        --hostname "$DB_HOST" \
        --network "$NETWORK" \
        --network-alias "$DB_HOST" \
        -e POSTGRES_DB="$POSTGRES_DB" \
        -e POSTGRES_USER="$POSTGRES_USER" \
        -e POSTGRES_PASSWORD="$POSTGRES_PASSWORD" \
        -v "$VOLUME:/var/lib/postgresql/data" \
        "$IMAGE"

fi

# 7. Wait for database readiness

echo "[7/8] Waiting for PostgreSQL..."

READY=false

for attempt in $(seq 1 30); do

    if podman exec "$CONTAINER" \
        pg_isready -U "$POSTGRES_USER" -d "$POSTGRES_DB" \
        >/dev/null 2>&1; then

        READY=true
        break
    fi

    echo "Waiting... attempt $attempt/30"
    sleep 2

done

if [[ "$READY" != "true" ]]; then
    echo "ERROR: PostgreSQL did not become ready."
    podman logs --tail 30 "$CONTAINER"
    exit 1
fi

echo "PostgreSQL is ready."

# 8. Verify network DNS and authentication

echo "[8/8] Testing database connectivity..."

podman run --rm \
    --network "$NETWORK" \
    -e PGPASSWORD="$POSTGRES_PASSWORD" \
    "$IMAGE" \
    psql -h "$DB_HOST" \
    -U "$POSTGRES_USER" \
    -d "$POSTGRES_DB" \
    -c "SELECT current_database(), current_user;"

echo "=========================================="
echo " Infrastructure setup completed!"
echo "=========================================="

echo "Network:   $NETWORK"
echo "Volume:    $VOLUME"
echo "Container: $CONTAINER"
echo "Database:  $POSTGRES_DB"
echo "=========================================="

podman ps --filter "name=$CONTAINER"

