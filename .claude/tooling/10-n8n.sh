#!/usr/bin/env bash
# 10-n8n.sh — Install n8n workflow automation (self-hosted)
# Runs as launchd service at localhost:5678
set -euo pipefail

N8N_PORT=5678
LABEL="ca.wealthgameplan.chatstack.n8n"
PLIST_DST="$HOME/Library/LaunchAgents/${LABEL}.plist"
N8N_DATA="$HOME/.n8n"

echo "→ [1/3] Installing n8n via npm..."
npm install -g n8n

echo "→ [2/3] Creating launchd plist..."
mkdir -p "$N8N_DATA"
cat > "$PLIST_DST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key> <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>$(which n8n)</string>
    <string>start</string>
    <string>--port</string>
    <string>${N8N_PORT}</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key>           <string>${HOME}</string>
    <key>N8N_USER_FOLDER</key><string>${N8N_DATA}</string>
    <key>N8N_PORT</key>       <string>${N8N_PORT}</string>
    <key>N8N_PROTOCOL</key>   <string>http</string>
    <key>N8N_HOST</key>       <string>localhost</string>
    <key>NODE_ENV</key>       <string>production</string>
    <key>PATH</key>           <string>/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin</string>
  </dict>
  <key>RunAtLoad</key>   <true/>
  <key>KeepAlive</key>   <true/>
  <key>StandardOutPath</key>  <string>/tmp/n8n.log</string>
  <key>StandardErrorPath</key><string>/tmp/n8n.err</string>
</dict>
</plist>
EOF

echo "→ [3/3] Loading launchd service..."
launchctl unload "$PLIST_DST" 2>/dev/null || true
launchctl load "$PLIST_DST"

echo "Waiting for n8n to start (up to 30s)..."
for i in {1..30}; do
  if curl -sf "http://localhost:${N8N_PORT}/healthz" > /dev/null 2>&1; then
    echo "✅ n8n running at http://localhost:${N8N_PORT}"
    echo "   First-run: open http://localhost:${N8N_PORT} to create owner account."
    exit 0
  fi
  sleep 1
done

echo "⚠️  n8n still starting after 30s. Check: tail -f /tmp/n8n.log"
