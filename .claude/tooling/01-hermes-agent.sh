#!/usr/bin/env bash
# 01-hermes-agent.sh — Install NousResearch Hermes Agent
# Wires: OpenRouter key → ~/.hermes/.env → launchd plist → OWUI connection
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LISTEN_PORT=8642
LABEL="ca.wealthgameplan.chatstack.hermes-agent"
PLIST_SRC="$SCRIPT_DIR/plists/hermes-agent.plist"
PLIST_DST="$HOME/Library/LaunchAgents/${LABEL}.plist"

: "${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY before running}"

echo "→ [1/4] Installing Hermes Agent..."
curl -fsSL https://raw.githubusercontent.com/NousResearch/hermes-agent/main/scripts/install.sh | bash

echo "→ [2/4] Writing ~/.hermes/.env..."
mkdir -p ~/.hermes
cat > ~/.hermes/.env <<EOF
OPENROUTER_API_KEY=${OPENROUTER_API_KEY}
API_BASE_URL=https://openrouter.ai/api/v1
LISTEN_PORT=${LISTEN_PORT}
EOF
chmod 600 ~/.hermes/.env

echo "→ [3/4] Installing launchd plist to ~/Library/LaunchAgents/..."
# Unload first if already loaded (ignore errors)
launchctl unload "$PLIST_DST" 2>/dev/null || true

# Substitute HOME into plist (in case the plist uses a literal path)
sed "s|/Users/adrianolaratta|$HOME|g" "$PLIST_SRC" > "$PLIST_DST"
launchctl load "$PLIST_DST"

echo "→ [4/4] Verifying service is up (wait up to 10s)..."
for i in {1..10}; do
  if curl -sf "http://localhost:${LISTEN_PORT}/v1/models" > /dev/null 2>&1; then
    echo "✅ Hermes Agent is responding on http://localhost:${LISTEN_PORT}/v1"
    echo
    echo "Next step: OWUI Admin → Connections → OpenAI → http://localhost:${LISTEN_PORT}/v1"
    echo "See OWUI-connections.md for detailed steps."
    exit 0
  fi
  sleep 1
done

echo "⚠️  Hermes Agent started but not yet responding after 10s."
echo "   Check logs: tail -f /tmp/hermes-agent.log /tmp/hermes-agent.err"
echo "   Verify PID: launchctl list | grep hermes-agent"
exit 1
