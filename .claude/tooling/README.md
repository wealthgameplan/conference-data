# Chat Stack Tooling — Install Package

Prepared by a cloud Claude Code session for execution on the local Mac at `adriano@wealthgameplan.ca`.

## Quick start

```bash
# Clone / pull this branch on your Mac
git clone https://github.com/wealthgameplan/conference-data.git
cd conference-data
git checkout claude/chat-stack-memory-tooling-t1v5R

# Export your OpenRouter key, then run everything
export OPENROUTER_API_KEY=sk-or-xxxx
cd .claude/tooling
chmod +x install-all.sh
./install-all.sh
```

Or run individual scripts in the order listed below.

---

## Install order

| # | Script | What it installs | Port / endpoint |
|---|--------|-----------------|-----------------|
| 1 | `01-hermes-agent.sh` | Hermes Agent (NousResearch) as launchd service | `localhost:8642/v1` |
| 2 | `02-brave-search-mcp.sh` | Brave Search MCP server | stdio / MCP |
| 3 | `03-playwright-mcp.sh` | Playwright MCP (browser automation) | stdio / MCP |
| 4 | `04-chrome-devtools-mcp.sh` | Chrome DevTools MCP | stdio / MCP |
| 5 | `05-crawl4ai.sh` | Crawl4AI (Python web crawler) | `localhost:11235` |
| 6 | `06-presenton.sh` | Presenton (AI presentation builder) | `localhost:8501` |
| 7 | `07-anthropic-plugin-dirs.sh` | Browse Anthropic plugin directories | local scan |
| 8 | `08-mem0.sh` | mem0 memory layer for AI agents | `localhost:8765` |
| 9 | `09-postiz.sh` | Postiz social scheduler | `localhost:3000` |
| 10 | `10-n8n.sh` | n8n workflow automation | `localhost:5678` |
| 11 | `11-twenty-crm.sh` | Twenty CRM + MCP bridge | `localhost:3001` |
| 12 | `12-virattt-dexter.sh` | virattt/dexter (stock research agent) | `localhost:8501` |

---

## Verification after running

```bash
# Check all launchd chatstack services
launchctl list | grep chatstack

# Hermes Agent API health
curl -s http://localhost:8642/v1/models | python3 -m json.tool | head -20

# OWUI connection check — see OWUI-connections.md
```

---

## Files in this package

```
.claude/tooling/
├── README.md                  ← you are here
├── install-all.sh             ← master orchestrator
├── 01-hermes-agent.sh
├── 02-brave-search-mcp.sh
├── 03-playwright-mcp.sh
├── 04-chrome-devtools-mcp.sh
├── 05-crawl4ai.sh
├── 06-presenton.sh
├── 07-anthropic-plugin-dirs.sh
├── 08-mem0.sh
├── 09-postiz.sh
├── 10-n8n.sh
├── 11-twenty-crm.sh
├── 12-virattt-dexter.sh
├── plists/
│   └── hermes-agent.plist     ← launchd service definition
├── envs/
│   └── hermes-agent.env.template
└── OWUI-connections.md        ← Admin → Connections guide
```

---

## GitHub Actions alternative

If you register this Mac as a self-hosted GitHub Actions runner, you can trigger
installs from the GitHub UI without touching the terminal:

**GitHub → repo Settings → Actions → Runners → New self-hosted runner → macOS**

Follow the token-based registration steps, start `./run.sh`, then use the
"Run workflow" button on the Actions tab to dispatch individual or all installs.

See `.github/workflows/install-tooling.yml` for the workflow definition.
