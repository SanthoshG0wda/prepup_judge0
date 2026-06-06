#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

source ./.env 2>/dev/null || true
BASE_URL="http://${JUDGE0_HOST:-localhost}:2358"
AUTH_HEADER="X-Auth-Token"
AUTH_TOKEN=""

if [[ -f judge0.conf ]]; then
  AUTH_HEADER="$(grep '^AUTHN_HEADER=' judge0.conf | cut -d= -f2- || true)"
  AUTH_TOKEN="$(grep '^AUTHN_TOKEN=' judge0.conf | cut -d= -f2- || true)"
fi

if [[ -n "$AUTH_TOKEN" ]]; then
  curl -fsS -H "${AUTH_HEADER:-X-Auth-Token}: $AUTH_TOKEN" "$BASE_URL/about"
else
  curl -fsS "$BASE_URL/about"
fi

echo
