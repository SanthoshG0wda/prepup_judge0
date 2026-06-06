#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

if [[ ! -f judge0.conf ]]; then
  echo "Missing judge0.conf. Run ./scripts/generate-secrets.sh first."
  exit 1
fi

COMPOSE="docker-compose"
if docker compose version >/dev/null 2>&1; then
  COMPOSE="docker compose"
fi

$COMPOSE up -d db redis
sleep 10
$COMPOSE up -d

echo "Judge0 is starting. Check health with:"
echo "  ./scripts/healthcheck.sh"
