#!/usr/bin/env bash
# 04-chrome-devtools-mcp.sh — Install Chrome DevTools Protocol MCP server
# Connects to a running Chrome instance via CDP for deep page introspection
set -euo pipefail

echo "→ [1/2] Installing @modelcontextprotocol/server-puppeteer via npm..."
npm install -g @modelcontextprotocol/server-puppeteer

echo "→ [2/2] Verifying..."
npx @modelcontextprotocol/server-puppeteer --version 2>/dev/null | head -1 || \
  echo "(version flag not supported — package installed OK)"

echo "✅ Chrome DevTools MCP (puppeteer) installed."
echo
echo "Usage: launch Chrome with --remote-debugging-port=9222 first, then:"
echo
echo "Add to ~/.claude/settings.json under mcpServers:"
cat <<'EOF'
  "puppeteer": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-puppeteer"]
  }
EOF
echo
echo "NOTE: For direct CDP, also consider github.com/browserbase/mcp-server-browserbase"
