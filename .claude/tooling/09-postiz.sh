#!/usr/bin/env bash
# 09-postiz.sh — Install Postiz (open-source social media scheduler)
# GitHub: https://github.com/gitroomhq/postiz-app
# Runs via Docker Compose; web UI at localhost:3000
set -euo pipefail

POSTIZ_PORT=3000
POSTIZ_DIR="$HOME/postiz"

if ! command -v docker &>/dev/null; then
  echo "ERROR: Docker is required for Postiz. Install Docker Desktop first."
  echo "  https://www.docker.com/products/docker-desktop/"
  exit 1
fi

if ! docker info &>/dev/null 2>&1; then
  echo "ERROR: Docker daemon not running. Start Docker Desktop first."
  exit 1
fi

echo "→ [1/3] Cloning Postiz..."
if [ -d "$POSTIZ_DIR" ]; then
  echo "  $POSTIZ_DIR already exists — pulling latest..."
  git -C "$POSTIZ_DIR" pull --ff-only
else
  git clone https://github.com/gitroomhq/postiz-app.git "$POSTIZ_DIR"
fi

echo "→ [2/3] Writing .env (minimal)..."
if [ ! -f "$POSTIZ_DIR/.env" ]; then
  cat > "$POSTIZ_DIR/.env" <<EOF
# Postiz environment — fill in your own secrets
MAIN_URL=http://localhost:${POSTIZ_PORT}
FRONTEND_URL=http://localhost:${POSTIZ_PORT}
NEXT_PUBLIC_BACKEND_URL=http://localhost:${POSTIZ_PORT}/api
JWT_SECRET=$(openssl rand -hex 32)
DATABASE_URL=postgresql://postiz:postiz@postiz-postgres:5432/postiz
REDIS_URL=redis://postiz-redis:6379
EOF
  chmod 600 "$POSTIZ_DIR/.env"
  echo "  ⚠️  Review $POSTIZ_DIR/.env and fill in social API keys before using."
else
  echo "  .env already exists — skipping."
fi

echo "→ [3/3] Starting Postiz via Docker Compose..."
cd "$POSTIZ_DIR"
docker compose up -d

sleep 5
if curl -sf "http://localhost:${POSTIZ_PORT}" > /dev/null 2>&1; then
  echo "✅ Postiz running at http://localhost:${POSTIZ_PORT}"
else
  echo "⚠️  Postiz may still be starting (can take 30-60s)."
  echo "   Check: docker compose -f $POSTIZ_DIR/docker-compose.yml logs -f"
fi

echo
echo "NOTE: Postiz is not a launchd service — it's managed by Docker Compose."
echo "To stop: cd $POSTIZ_DIR && docker compose down"
echo "To start: cd $POSTIZ_DIR && docker compose up -d"
