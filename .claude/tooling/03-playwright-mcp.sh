#!/usr/bin/env bash
# 03-playwright-mcp.sh — Install Playwright MCP server (Microsoft)
# Gives Claude real browser control: click, fill, screenshot, navigate
set -euo pipefail

echo "→ [1/3] Installing @playwright/mcp via npm..."
npm install -g @playwright/mcp

echo "→ [2/3] Installing Playwright browser binaries (chromium)..."
npx playwright install chromium

echo "→ [3/3] Verifying..."
npx @playwright/mcp --version 2>/dev/null | head -1 || echo "(version flag not supported — package installed OK)"

echo "✅ Playwright MCP installed."
echo
echo "Add to ~/.claude/settings.json under mcpServers:"
cat <<'EOF'
  "playwright": {
    "command": "npx",
    "args": ["@playwright/mcp", "--browser", "chromium"]
  }
EOF
