#!/usr/bin/env bash
# 07-anthropic-plugin-dirs.sh — Browse and catalogue Anthropic plugin/MCP directories
# Scans: Claude Code MCP dirs, OWUI plugin dirs, Anthropic's official MCP server list
set -euo pipefail

REPORT="$HOME/.claude/anthropic-plugin-scan-$(date +%Y%m%d).md"

echo "→ Scanning Anthropic/Claude plugin directories..."
{
  echo "# Anthropic Plugin Directory Scan"
  echo "Generated: $(date)"
  echo

  echo "## Claude Code MCP servers (~/.claude/settings.json)"
  if [ -f "$HOME/.claude/settings.json" ]; then
    python3 -c "
import json, sys
d = json.load(open('$HOME/.claude/settings.json'))
mcps = d.get('mcpServers', {})
for name, cfg in mcps.items():
    print(f'  • {name}: {cfg.get(\"command\",\"\")} {\" \".join(cfg.get(\"args\",[]))}')
if not mcps:
    print('  (none configured)')
"
  else
    echo "  (settings.json not found)"
  fi
  echo

  echo "## OWUI plugin/tool directories"
  for candidate in \
    "$HOME/.config/open-webui/plugins" \
    "$HOME/Library/Application Support/open-webui/plugins" \
    "$HOME/.local/share/open-webui" \
    "/usr/local/share/open-webui"; do
    if [ -d "$candidate" ]; then
      echo "  Found: $candidate"
      find "$candidate" -maxdepth 2 -name "*.py" -o -name "*.json" 2>/dev/null | head -20 | sed 's/^/    /'
    fi
  done
  echo

  echo "## Homebrew-installed MCP-related packages"
  brew list 2>/dev/null | grep -i -E "mcp|claude|anthropic" | sed 's/^/  • /' || echo "  (brew not found or no matches)"
  echo

  echo "## npm global MCP packages"
  npm list -g --depth=0 2>/dev/null | grep -i -E "mcp|claude|anthropic|playwright|puppeteer" | sed 's/^/  • /' || echo "  (none found)"
  echo

  echo "## pip-installed MCP/AI packages"
  pip3 list 2>/dev/null | grep -i -E "mcp|claude|anthropic|crawl4ai|mem0" | sed 's/^/  • /' || echo "  (none found)"
  echo

  echo "## Official Anthropic MCP servers (known list)"
  cat <<'KNOWN'
  Source: https://github.com/modelcontextprotocol/servers
  • @modelcontextprotocol/server-brave-search
  • @modelcontextprotocol/server-puppeteer
  • @modelcontextprotocol/server-github
  • @modelcontextprotocol/server-filesystem
  • @modelcontextprotocol/server-postgres
  • @modelcontextprotocol/server-slack
  • @modelcontextprotocol/server-google-maps
  • @modelcontextprotocol/server-memory
  • @modelcontextprotocol/server-sequential-thinking
  • @playwright/mcp
KNOWN

} > "$REPORT"

echo "✅ Plugin scan complete. Report saved to: $REPORT"
cat "$REPORT"
