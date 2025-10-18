#!/usr/bin/env bash
set -euo pipefail

TOPIC=${1:-device.transactions}

docker compose exec -T redpanda-0 bash -lc "cat <<'EOF' | rpk topic produce $TOPIC
{"deviceId":"ap-123","ts":"2025-10-18T14:30:00+05:30","category":"laptop","brand":"Apple","action":"connect","signal":-61}
EOF
"

echo "Sent one JSON record to topic: $TOPIC"
