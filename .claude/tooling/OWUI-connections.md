# OWUI Admin → Connections Guide

Step-by-step for wiring each new endpoint into Open WebUI at `http://localhost:8080`.

**Prerequisites**: Admin account signed in as `adriano@wealthgameplan.ca`

---

## 1. Hermes Agent (localhost:8642)

> Exposes NousResearch Hermes models via OpenRouter through an OpenAI-compatible API.

1. Go to **Admin Panel** → **Settings** → **Connections**
2. Under **OpenAI API**, click **+ Add connection**
3. Fill in:
   - **URL**: `http://localhost:8642/v1`
   - **API Key**: *(leave blank or use your OpenRouter key — Hermes Agent injects it)*
   - **Name**: `Hermes Agent (OpenRouter)`
4. Click **Verify** — you should see a green checkmark and model count
5. Click **Save**
6. Models now appear in the model picker prefixed by the connection name

**Verify via curl:**
```bash
curl -s http://localhost:8642/v1/models | python3 -m json.tool | grep '"id"' | head -10
```

---

## 2. Existing connections (reference)

These were wired in the previous session — do not change.

| Name | URL | Models |
|------|-----|--------|
| OpenRouter | `https://openrouter.ai/api/v1` | 358 |
| Gemini | `https://generativelanguage.googleapis.com/v1beta/openai` | 53 |

---

## 3. Crawl4AI (localhost:11235)

Crawl4AI is a crawler/scraper, not an OpenAI-compatible LLM endpoint.
Wire it as an **External Tool** or use it via Python/API directly.

**Verify it's running:**
```bash
curl -s http://localhost:11235/health
```

---

## 4. n8n (localhost:5678)

n8n is a workflow automation tool. It is not wired into OWUI.
Access it directly at http://localhost:5678.

You can build n8n workflows that call OWUI's API:
- OWUI API base: `http://localhost:8080/api/v1`
- Auth: Bearer token from OWUI Admin → Settings → Account → API Keys

---

## 5. Postiz (localhost:3000) & Twenty CRM (localhost:3001)

These are standalone web apps. Access via browser — no OWUI wiring needed.

---

## Refreshing model lists

After adding a connection, if models don't appear:
1. **Admin Panel** → **Settings** → **Connections** → click the **↻** refresh icon next to the connection
2. Or: `curl -X POST http://localhost:8080/openai/config/update -H "Authorization: Bearer <token>" -H "Content-Type: application/json" -d '{}'`

---

## Troubleshooting

| Symptom | Fix |
|---------|-----|
| "Connection refused" on verify | Run `launchctl list \| grep chatstack` — service may be down |
| Models show but can't chat | Check API key is valid in `~/.hermes/.env` |
| Model count = 0 | Hermes Agent started but OpenRouter key invalid |
| OWUI 502 on /openai/... | Use `/openai/config/update` not `/api/v1/openai/...` (see chat_stack_setup.md) |
