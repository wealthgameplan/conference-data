#!/usr/bin/env bash
# 05-crawl4ai.sh — Install Crawl4AI (AI-optimized web crawler)
# Runs an async REST service at localhost:11235
set -euo pipefail

CRAWL4AI_PORT=11235
LABEL="ca.wealthgameplan.chatstack.crawl4ai"
PLIST_DST="$HOME/Library/LaunchAgents/${LABEL}.plist"

echo "→ [1/4] Installing crawl4ai via pip..."
pip3 install crawl4ai

echo "→ [2/4] Running crawl4ai post-install setup (downloads browser binaries)..."
python3 -m crawl4ai.setup 2>/dev/null || crawl4ai-setup 2>/dev/null || \
  echo "(skipped setup — run 'python3 -m crawl4ai.setup' manually if needed)"

echo "→ [3/4] Creating launchd plist..."
cat > "$PLIST_DST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>           <string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array>
    <string>$(which python3)</string>
    <string>-m</string>
    <string>crawl4ai.server</string>
    <string>--port</string>
    <string>${CRAWL4AI_PORT}</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key> <string>${HOME}</string>
    <key>PATH</key> <string>/usr/local/bin:/usr/bin:/bin:/opt/homebrew/bin</string>
  </dict>
  <key>RunAtLoad</key>   <true/>
  <key>KeepAlive</key>   <true/>
  <key>StandardOutPath</key>  <string>/tmp/crawl4ai.log</string>
  <key>StandardErrorPath</key><string>/tmp/crawl4ai.err</string>
</dict>
</plist>
EOF

echo "→ [4/4] Loading launchd service..."
launchctl unload "$PLIST_DST" 2>/dev/null || true
launchctl load "$PLIST_DST"

sleep 3
if curl -sf "http://localhost:${CRAWL4AI_PORT}/health" > /dev/null 2>&1; then
  echo "✅ Crawl4AI running at http://localhost:${CRAWL4AI_PORT}"
else
  echo "⚠️  Crawl4AI may still be starting. Check: tail -f /tmp/crawl4ai.log"
fi
