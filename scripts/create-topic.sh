#!/usr/bin/env bash
set -euo pipefail

TOPIC=${1:-device.transactions}

echo "Creating topic: $TOPIC (if not exists)"
docker compose exec -T redpanda-0 rpk topic create "$TOPIC" || true

echo "Existing topics:"
docker compose exec -T redpanda-0 rpk topic list
