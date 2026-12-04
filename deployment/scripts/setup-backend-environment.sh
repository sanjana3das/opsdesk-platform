#!/bin/bash

set -e

PROJECT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"
BACKEND_DIR="$PROJECT_DIR/backend"

echo "======================================"
echo " OpsDesk Backend Environment Setup"
echo "======================================"

echo "[1/5] Checking Python..."
python3 --version

echo "[2/5] Checking pip..."
python3 -m pip --version

echo "[3/5] Creating virtual environment..."

if [ ! -d "$BACKEND_DIR/venv" ]; then
    python3 -m venv "$BACKEND_DIR/venv"
else
    echo "Virtual environment already exists."
fi

echo "[4/5] Installing backend requirements..."

"$BACKEND_DIR/venv/bin/python" -m pip install --upgrade pip
"$BACKEND_DIR/venv/bin/python" -m pip install -r "$BACKEND_DIR/requirements.txt"

echo "[5/5] Verifying installation..."

"$BACKEND_DIR/venv/bin/python" -m pip show fastapi
"$BACKEND_DIR/venv/bin/python" -m pip show uvicorn

echo "======================================"
echo " Backend environment setup completed!"
echo "======================================"
echo "Activate using:"
echo "source backend/venv/bin/activate"
