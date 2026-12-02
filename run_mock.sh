#!/usr/bin/env bash
# Run Pocket Brain Hub in mock mode on port 8001
# Usage: ./run_mock.sh

set -euo pipefail

cd "$(dirname "$0")/hub"

echo "Starting Pocket Brain Hub in mock mode on port 8001..."
echo "PB_MODE=mock"
echo "OpenAPI docs: http://localhost:8001/docs"
echo ""

PB_MODE=mock PB_TOKEN=demo-token-123 python -m uvicorn main:app --host 0.0.0.0 --port 8001 --reload