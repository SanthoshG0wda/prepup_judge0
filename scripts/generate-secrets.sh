#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF_EXAMPLE="$ROOT_DIR/judge0.conf.example"
CONF_FILE="$ROOT_DIR/judge0.conf"
ENV_EXAMPLE="$ROOT_DIR/.env.example"
ENV_FILE="$ROOT_DIR/.env"

if [[ -f "$CONF_FILE" ]]; then
  echo "judge0.conf already exists. Move or remove it before generating a new one."
  exit 1
fi

if [[ ! -f "$CONF_EXAMPLE" ]]; then
  echo "Missing $CONF_EXAMPLE"
  exit 1
fi

token() {
  openssl rand -hex 32
}

cp "$CONF_EXAMPLE" "$CONF_FILE"
sed -i "s/CHANGE_ME_JUDGE0_AUTH_TOKEN/$(token)/" "$CONF_FILE"
sed -i "s/CHANGE_ME_JUDGE0_AUTHZ_TOKEN/$(token)/" "$CONF_FILE"
sed -i "s/CHANGE_ME_REDIS_PASSWORD/$(token)/" "$CONF_FILE"
sed -i "s/CHANGE_ME_POSTGRES_PASSWORD/$(token)/" "$CONF_FILE"
sed -i "s/CHANGE_ME_SECRET_KEY_BASE/$(token)$(token)/" "$CONF_FILE"

if [[ ! -f "$ENV_FILE" && -f "$ENV_EXAMPLE" ]]; then
  cp "$ENV_EXAMPLE" "$ENV_FILE"
fi

echo "Generated:"
echo "  $CONF_FILE"
echo "  $ENV_FILE"
echo
echo "Use this value in backend/.env as JUDGE0_API_KEY:"
grep '^AUTHN_TOKEN=' "$CONF_FILE" | cut -d= -f2-
