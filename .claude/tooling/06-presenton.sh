#!/usr/bin/env bash
# 06-presenton.sh — Install Presenton (AI-powered presentation builder)
# GitHub: https://github.com/presenton/presenton
# Runs as a local web app (Docker or Python)
set -euo pipefail

PRESENTON_PORT=8501
LABEL="ca.wealthgameplan.chatstack.presenton"
PLIST_DST="$HOME/Library/LaunchAgents/${LABEL}.plist"

# Prefer Docker if available, fall back to pip
if command -v docker &>/dev/null && docker info &>/dev/null 2>&1; then
  echo "→ [1/3] Pulling Presenton Docker image..."
  docker pull presenton/presenton:latest

  echo "→ [2/3] Creating launchd plist (Docker run)..."
  cat > "$PLIST_DST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key> <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>$(which docker)</string>
    <string>run</string>
    <string>--rm</string>
    <string>-p</string>
    <string>${PRESENTON_PORT}:8501</string>
    <string>--name</string>
    <string>presenton</string>
    <string>presenton/presenton:latest</string>
  </array>
  <key>RunAtLoad</key>   <true/>
  <key>KeepAlive</key>   <true/>
  <key>StandardOutPath</key>  <string>/tmp/presenton.log</string>
  <key>StandardErrorPath</key><string>/tmp/presenton.err</string>
</dict>
</plist>
EOF

else
  echo "→ [1/3] Docker not found — installing via pip..."
  pip3 install presenton 2>/dev/null || {
    echo "pip install failed. Cloning from source..."
    git clone https://github.com/presenton/presenton.git ~/presenton
    pip3 install -r ~/presenton/requirements.txt
  }

  echo "→ [2/3] Creating launchd plist (Python run)..."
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
    <string>${HOME}/presenton/app.py</string>
    <string>--server.port</string>
    <string>${PRESENTON_PORT}</string>
  </array>
  <key>RunAtLoad</key>   <true/>
  <key>KeepAlive</key>   <true/>
  <key>StandardOutPath</key>  <string>/tmp/presenton.log</string>
  <key>StandardErrorPath</key><string>/tmp/presenton.err</string>
</dict>
</plist>
EOF
fi

echo "→ [3/3] Loading launchd service..."
launchctl unload "$PLIST_DST" 2>/dev/null || true
launchctl load "$PLIST_DST"

sleep 5
if curl -sf "http://localhost:${PRESENTON_PORT}" > /dev/null 2>&1; then
  echo "✅ Presenton running at http://localhost:${PRESENTON_PORT}"
else
  echo "⚠️  Presenton may still be starting. Check: tail -f /tmp/presenton.log"
fi
