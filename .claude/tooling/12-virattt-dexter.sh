#!/usr/bin/env bash
# 12-virattt-dexter.sh — Install virattt/dexter (AI stock research agent)
# GitHub: https://github.com/virattt/dexter
# Streamlit web UI at localhost:8502 (8501 may be taken by presenton)
set -euo pipefail

DEXTER_PORT=8502
LABEL="ca.wealthgameplan.chatstack.dexter"
PLIST_DST="$HOME/Library/LaunchAgents/${LABEL}.plist"
DEXTER_DIR="$HOME/dexter"

: "${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY before running}"
# Dexter also benefits from a financial data API key:
FINANCIAL_API_KEY="${FINANCIAL_DATASETS_API_KEY:-}"

echo "→ [1/4] Cloning virattt/dexter..."
if [ -d "$DEXTER_DIR" ]; then
  echo "  $DEXTER_DIR already exists — pulling latest..."
  git -C "$DEXTER_DIR" pull --ff-only
else
  git clone https://github.com/virattt/dexter.git "$DEXTER_DIR"
fi

echo "→ [2/4] Installing Python dependencies..."
pip3 install -r "$DEXTER_DIR/requirements.txt"

echo "→ [3/4] Writing .env..."
cat > "$DEXTER_DIR/.env" <<EOF
OPENAI_API_KEY=${OPENROUTER_API_KEY}
OPENAI_BASE_URL=https://openrouter.ai/api/v1
FINANCIAL_DATASETS_API_KEY=${FINANCIAL_API_KEY}
EOF
chmod 600 "$DEXTER_DIR/.env"

echo "→ [4/4] Creating launchd plist..."
cat > "$PLIST_DST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key> <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>$(which python3)</string>
    <string>-m</string>
    <string>streamlit</string>
    <string>run</string>
    <string>${DEXTER_DIR}/app.py</string>
    <string>--server.port</string>
    <string>${DEXTER_PORT}</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key> <string>${HOME}</string>
    <key>OPENAI_API_KEY</key>  <string>${OPENROUTER_API_KEY}</string>
    <key>OPENAI_BASE_URL</key> <string>https://openrouter.ai/api/v1</string>
    <key>FINANCIAL_DATASETS_API_KEY</key> <string>${FINANCIAL_API_KEY}</string>
  </dict>
  <key>WorkingDirectory</key> <string>${DEXTER_DIR}</string>
  <key>RunAtLoad</key>   <true/>
  <key>KeepAlive</key>   <true/>
  <key>StandardOutPath</key>  <string>/tmp/dexter.log</string>
  <key>StandardErrorPath</key><string>/tmp/dexter.err</string>
</dict>
</plist>
EOF

launchctl unload "$PLIST_DST" 2>/dev/null || true
launchctl load "$PLIST_DST"

sleep 5
if curl -sf "http://localhost:${DEXTER_PORT}" > /dev/null 2>&1; then
  echo "✅ Dexter running at http://localhost:${DEXTER_PORT}"
else
  echo "⚠️  Dexter may still be starting. Check: tail -f /tmp/dexter.log"
  echo "   Optional: set FINANCIAL_DATASETS_API_KEY for premium data."
fi
