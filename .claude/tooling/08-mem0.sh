#!/usr/bin/env bash
# 08-mem0.sh — Install mem0 memory layer for AI agents
# GitHub: https://github.com/mem0ai/mem0
# Runs alongside Basic Memory; ports: REST API at 8888, MCP stdio
set -euo pipefail

MEM0_PORT=8888
LABEL="ca.wealthgameplan.chatstack.mem0"
PLIST_DST="$HOME/Library/LaunchAgents/${LABEL}.plist"
MEM0_DIR="$HOME/.mem0"

: "${OPENAI_API_KEY:-}" # optional — mem0 can use OpenRouter too
: "${OPENROUTER_API_KEY:?Set OPENROUTER_API_KEY before running}"

echo "→ [1/4] Installing mem0ai via pip..."
pip3 install mem0ai

echo "→ [2/4] Writing mem0 config..."
mkdir -p "$MEM0_DIR"
cat > "$MEM0_DIR/config.yaml" <<EOF
# mem0 configuration
# Docs: https://docs.mem0.ai/open-source/quickstart
version: v1.1

embedder:
  provider: openai
  config:
    model: text-embedding-3-small
    api_key: "${OPENROUTER_API_KEY}"
    base_url: "https://openrouter.ai/api/v1"

llm:
  provider: openai
  config:
    model: "openai/gpt-4o-mini"
    api_key: "${OPENROUTER_API_KEY}"
    base_url: "https://openrouter.ai/api/v1"

vector_store:
  provider: qdrant
  config:
    collection_name: mem0
    host: localhost
    port: 6333
    embedding_model_dims: 1536
EOF
chmod 600 "$MEM0_DIR/config.yaml"

echo "→ [3/4] Creating launchd plist..."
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
    <string>mem0.server</string>
    <string>--port</string>
    <string>${MEM0_PORT}</string>
  </array>
  <key>EnvironmentVariables</key>
  <dict>
    <key>HOME</key> <string>${HOME}</string>
    <key>OPENROUTER_API_KEY</key> <string>${OPENROUTER_API_KEY}</string>
    <key>MEM0_CONFIG</key> <string>${MEM0_DIR}/config.yaml</string>
  </dict>
  <key>RunAtLoad</key>   <true/>
  <key>KeepAlive</key>   <true/>
  <key>StandardOutPath</key>  <string>/tmp/mem0.log</string>
  <key>StandardErrorPath</key><string>/tmp/mem0.err</string>
</dict>
</plist>
EOF

echo "→ [4/4] Loading launchd service..."
launchctl unload "$PLIST_DST" 2>/dev/null || true
launchctl load "$PLIST_DST"

sleep 3
if curl -sf "http://localhost:${MEM0_PORT}/health" > /dev/null 2>&1; then
  echo "✅ mem0 running at http://localhost:${MEM0_PORT}"
else
  echo "⚠️  mem0 server may not expose /health — check: tail -f /tmp/mem0.log"
  echo "   NOTE: If mem0 doesn't have a built-in server, use it as a Python library or MCP tool."
  echo "   See: https://docs.mem0.ai/open-source/quickstart"
fi

echo
echo "Add to ~/.claude/settings.json under mcpServers for MCP mode:"
cat <<'EOF'
  "mem0": {
    "command": "python3",
    "args": ["-m", "mem0.mcp"],
    "env": { "MEM0_CONFIG": "~/.mem0/config.yaml" }
  }
EOF
