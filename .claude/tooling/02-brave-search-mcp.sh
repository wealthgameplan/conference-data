#!/usr/bin/env bash
# 02-brave-search-mcp.sh — Install Brave Search MCP server
# Requires: BRAVE_API_KEY (get one free at https://brave.com/search/api/)
# After install, add to Claude Code MCP config or OWUI MCP settings.
set -euo pipefail

: "${BRAVE_API_KEY:?Set BRAVE_API_KEY before running (get one at https://brave.com/search/api/)}"

echo "→ [1/3] Installing @modelcontextprotocol/server-brave-search via npm..."
npm install -g @modelcontextprotocol/server-brave-search

echo "→ [2/3] Writing ~/.brave-search-mcp.env..."
cat > ~/.brave-search-mcp.env <<EOF
BRAVE_API_KEY=${BRAVE_API_KEY}
EOF
chmod 600 ~/.brave-search-mcp.env

echo "→ [3/3] Verifying install..."
if npx -y @modelcontextprotocol/server-brave-search --version 2>/dev/null | head -1; then
  :
elif command -v brave-search-mcp &>/dev/null; then
  brave-search-mcp --version 2>/dev/null | head -1 || true
fi

echo "✅ Brave Search MCP installed."
echo
echo "Add to ~/.claude/settings.json under mcpServers:"
cat <<'EOF'
  "brave-search": {
    "command": "npx",
    "args": ["-y", "@modelcontextprotocol/server-brave-search"],
    "env": { "BRAVE_API_KEY": "<your-key>" }
  }
EOF
