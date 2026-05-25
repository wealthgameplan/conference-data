#!/usr/bin/env bash
# install-all.sh — master orchestrator for chat stack tooling
# Run from this directory: ./install-all.sh
# Prerequisites: export OPENROUTER_API_KEY=sk-or-xxxx
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

log()  { echo "[install-all] $*"; }
step() { echo; echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"; echo "  STEP $1"; echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"; }

# Guard
: "${OPENROUTER_API_KEY:?ERROR: Set OPENROUTER_API_KEY before running}"

SCRIPTS=(
  "01-hermes-agent.sh"
  "02-brave-search-mcp.sh"
  "03-playwright-mcp.sh"
  "04-chrome-devtools-mcp.sh"
  "05-crawl4ai.sh"
  "06-presenton.sh"
  "07-anthropic-plugin-dirs.sh"
  "08-mem0.sh"
  "09-postiz.sh"
  "10-n8n.sh"
  "11-twenty-crm.sh"
  "12-virattt-dexter.sh"
)

FAILED=()

for i in "${!SCRIPTS[@]}"; do
  script="${SCRIPTS[$i]}"
  step "$((i+1))/${#SCRIPTS[@]} — $script"
  if bash "$SCRIPT_DIR/$script"; then
    log "✅ $script succeeded"
  else
    log "❌ $script failed — continuing with rest"
    FAILED+=("$script")
  fi
done

echo
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  SUMMARY"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
if [ ${#FAILED[@]} -eq 0 ]; then
  echo "✅ All ${#SCRIPTS[@]} installs succeeded"
else
  echo "⚠️  ${#FAILED[@]} install(s) failed:"
  for f in "${FAILED[@]}"; do echo "   • $f"; done
  echo
  echo "Re-run individual scripts to retry."
fi

echo
echo "Next: follow OWUI-connections.md to wire up the new endpoints."
