#!/usr/bin/env bash
# 11-twenty-crm.sh — Install Twenty CRM (open-source Salesforce alternative) + MCP bridge
# GitHub: https://github.com/twentyhq/twenty
# Web UI at localhost:3001; MCP bridge at stdio
set -euo pipefail

TWENTY_PORT=3001
TWENTY_DIR="$HOME/twenty"

if ! command -v docker &>/dev/null; then
  echo "ERROR: Docker is required for Twenty CRM. Install Docker Desktop first."
  exit 1
fi

if ! docker info &>/dev/null 2>&1; then
  echo "ERROR: Docker daemon not running. Start Docker Desktop first."
  exit 1
fi

echo "→ [1/4] Downloading Twenty Docker Compose config..."
mkdir -p "$TWENTY_DIR"
curl -fsSL \
  https://raw.githubusercontent.com/twentyhq/twenty/main/packages/twenty-docker/docker-compose.yml \
  -o "$TWENTY_DIR/docker-compose.yml"

echo "→ [2/4] Writing .env..."
if [ ! -f "$TWENTY_DIR/.env" ]; then
  APP_SECRET=$(openssl rand -hex 32)
  cat > "$TWENTY_DIR/.env" <<EOF
# Twenty CRM env
TAG=latest
SIGN_IN_PREFILLED=true
APP_SECRET=${APP_SECRET}
PG_DATABASE_PASSWORD=$(openssl rand -hex 16)
SERVER_URL=http://localhost:${TWENTY_PORT}
FRONTEND_URL=http://localhost:${TWENTY_PORT}
EOF
  chmod 600 "$TWENTY_DIR/.env"
else
  echo "  .env already exists — skipping."
fi

echo "→ [3/4] Starting Twenty via Docker Compose..."
cd "$TWENTY_DIR"
docker compose up -d

echo "→ [4/4] Installing Twenty MCP server..."
npm install -g @twenty-crm/mcp-server 2>/dev/null || \
  pip3 install twenty-mcp 2>/dev/null || \
  echo "  ⚠️  Twenty MCP package not found on npm/pip. Check https://twenty.com/developers for MCP docs."

sleep 10
if curl -sf "http://localhost:${TWENTY_PORT}" > /dev/null 2>&1; then
  echo "✅ Twenty CRM running at http://localhost:${TWENTY_PORT}"
else
  echo "⚠️  Twenty may still be initialising (DB migrations take ~60s)."
  echo "   Check: docker compose -f $TWENTY_DIR/docker-compose.yml logs -f"
fi

echo
echo "First-run: open http://localhost:${TWENTY_PORT}, sign up, get your API key."
echo "Then add to ~/.claude/settings.json:"
cat <<'EOF'
  "twenty": {
    "command": "npx",
    "args": ["-y", "@twenty-crm/mcp-server"],
    "env": { "TWENTY_API_KEY": "<your-key>", "TWENTY_BASE_URL": "http://localhost:3001" }
  }
EOF
