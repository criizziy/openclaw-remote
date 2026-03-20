# OpenClaw Deal Finder — Colombia

Autonomous AI agent on AWS Lightsail that finds investment deals via WhatsApp. Two modes:

- **/realestate** — Scans FincaRaiz & MetroCuadrado for properties with >= 11% annual return
- **/cars** — Scans car listing sites for vehicles priced >= 15% below market value

## Architecture

```
┌─────────────────────┐         ┌──────────────────────┐
│   Your Phone        │◄───────►│  AWS Lightsail        │
│   WhatsApp          │  msgs   │  3.81.232.116         │
│   +573506194189     │         │  Ubuntu 24.04, 2GB    │
└─────────────────────┘         │                       │
                                │  OpenClaw Gateway     │
                                │  ├── WhatsApp channel │
                                │  ├── Chromium headless│
                                │  ├── Skills (2)       │
                                │  └── Cron scheduler   │
                                └──────────┬────────────┘
                                           │
                                           ▼
                                ┌──────────────────────┐
                                │  Anthropic API        │
                                │  Claude Haiku 4.5     │
                                │  (the "brain")        │
                                └──────────────────────┘
```

## Prerequisites

- AWS CLI v2 (`aws --version`)
- SSH access configured (see SSH Setup below)
- API keys in `.env` file

## Project Structure

```
openclaw-bogota/
├── .env                           # API keys (DO NOT COMMIT)
├── .gitignore
├── CLAUDE.md                      # Claude Code project context
├── README.md                      # This file
├── config/
│   ├── AGENTS.md                  # Agent persona, safety rules, mode switching
│   ├── openclaw.json              # OpenClaw config (reference — server has live copy)
│   └── openclaw.service           # systemd unit file
├── scripts/
│   ├── setup-server.sh            # Server bootstrap (Node.js, OpenClaw, Chromium, swap)
│   └── deploy-config.sh           # Deploy all config to server
├── skills/
│   ├── bogota-realestate/
│   │   └── SKILL.md               # Real estate financial model + search strategy
│   └── cars/
│       └── SKILL.md               # Car deal finder + resale profit model
├── specs/                         # Implementation specs by phase
│   ├── phase-1-aws-infra.md
│   ├── phase-2-server-setup.md
│   ├── phase-3-agent-config.md
│   ├── phase-4-channels-cron.md
│   └── phase-5-testing.md
└── docs/
    └── architecture.md            # Detailed architecture diagram
```

## Environment Variables (.env)

```bash
ANTHROPIC_API_KEY=sk-ant-...       # Required — Claude API
GROQ_API_KEY=gsk_...               # Optional — free fallback model
GEMINI_API_KEY=AIza...             # Optional — free fallback model
AWS_ACCESS_KEY_ID=AKIA...          # AWS Lightsail management
AWS_SECRET_ACCESS_KEY=...          # AWS Lightsail management
WHATSAPP_NUMBER=+573506194189      # WhatsApp number for alerts
```

## SSH Setup

SSH config entry (`~/.ssh/config`):

```
Host openclaw
  HostName 3.81.232.116
  User ubuntu
  IdentityFile ~/.ssh/lightsail-openclaw.pem
```

AWS profile (`~/.aws/config`):

```ini
[profile personal]
region = us-east-1
output = json
```

## Server Management

### Connect

```bash
ssh openclaw
```

### Service Control

```bash
# Status
ssh openclaw "sudo systemctl status openclaw"

# Restart (needed after config changes)
ssh openclaw "sudo systemctl restart openclaw"

# Stop
ssh openclaw "sudo systemctl stop openclaw"

# Logs (systemd)
ssh openclaw "sudo journalctl -u openclaw --no-pager -n 50"
```

### OpenClaw Commands

```bash
# Live logs (most useful for debugging)
ssh openclaw "openclaw logs --follow"

# Check all channel status
ssh openclaw "openclaw channels status"

# Check browser status
ssh openclaw "openclaw browser status"

# Start browser (needed after gateway restart)
ssh openclaw "openclaw browser start"

# Take a screenshot of what the browser sees
ssh openclaw "openclaw browser screenshot"
# Then: scp openclaw:~/.openclaw/media/browser/<id>.png /tmp/screenshot.png

# Check current model
ssh openclaw "cat ~/.openclaw/openclaw.json | python3 -c \"import sys,json;d=json.load(sys.stdin);print(d['agents']['defaults']['model'])\""

# Switch model
ssh openclaw "openclaw config set agents.defaults.model.primary 'anthropic/claude-haiku-4-5'"
ssh openclaw "sudo systemctl restart openclaw && sleep 5 && openclaw browser start"

# Run doctor (diagnose config issues)
ssh openclaw "openclaw doctor"

# List cron jobs
ssh openclaw "openclaw cron list"

# Trigger a cron job manually
ssh openclaw -t "openclaw cron run <jobId>"
```

### Deploy Config Changes

After editing files locally:

```bash
# Deploy everything (skills, AGENTS.md, openclaw.json, service file, .env)
./scripts/deploy-config.sh

# Or deploy individual files:
scp config/AGENTS.md openclaw:~/.openclaw/workspace/AGENTS.md
scp skills/bogota-realestate/SKILL.md openclaw:~/.openclaw/workspace/skills/bogota-realestate/SKILL.md
scp skills/cars/SKILL.md openclaw:~/.openclaw/workspace/skills/cars/SKILL.md

# Always restart after config changes
ssh openclaw "sudo systemctl restart openclaw && sleep 5 && openclaw browser start"
```

### Update API Keys

```bash
# Edit .env locally, then push to server:
scp .env openclaw:~/.openclaw/.env
ssh openclaw "sudo systemctl restart openclaw && sleep 5 && openclaw browser start"
```

## WhatsApp Commands

| Command | Action |
|---------|--------|
| `/new` | Reset conversation (start fresh) |
| `/reset` | Same as /new |
| `/realestate` | Switch to real estate mode |
| `/cars` | Switch to car deals mode |
| `/model` | Show available models |
| `/model anthropic/claude-haiku-4-5` | Switch to Haiku (cheapest) |
| `/model anthropic/claude-sonnet-4-6` | Switch to Sonnet (smartest) |
| `/model groq/llama-3.3-70b-versatile` | Switch to Groq (free) |

## Model Options

| Model | Cost | Quality | Notes |
|-------|------|---------|-------|
| `anthropic/claude-haiku-4-5` | ~$0.20/scan | Good | **Current default** — cheapest Anthropic |
| `anthropic/claude-sonnet-4-6` | ~$1.50-3/scan | Best | Best reasoning, higher cost |
| `groq/llama-3.3-70b-versatile` | Free | Medium | Rate limited (30 req/min) |
| `google/gemini-2.0-flash` | Free | Medium | Requires API enabled in GCP Console |

## Remote Browser Debugging

To visually see and control the remote browser (e.g., to log into sites):

```bash
# Terminal 1: open SSH tunnel (leave running)
ssh -L 9222:127.0.0.1:18800 openclaw -N

# Then in Chrome: open http://localhost:9222/json
# Click any devtoolsFrontendUrl to inspect that tab
```

### Navigate and screenshot from CLI

```bash
# Navigate
ssh openclaw 'openclaw browser navigate "https://example.com"'

# Wait for content
ssh openclaw 'openclaw browser wait --text "some text" --timeout 10000'

# Screenshot
ssh openclaw 'openclaw browser screenshot'
scp openclaw:~/.openclaw/media/browser/<filename>.png /tmp/screenshot.png

# Page snapshot (text content)
ssh openclaw 'openclaw browser snapshot --format aria --limit 200'
```

## Cron Jobs

### Add daily real estate scan (7 AM Colombia time)

```bash
ssh openclaw -t 'openclaw cron add \
  --name "Scan Bogota Real Estate" \
  --cron "0 7 * * *" \
  --tz "America/Bogota" \
  --session isolated \
  --message "Run the bogota_realestate_scanner skill. Search FincaRaiz and Metrocuadrado for properties for sale in Bogota. Compare with rental prices. Calculate total return. Report any properties with >= 11% total annual return on equity." \
  --announce \
  --channel whatsapp \
  --to "user:+573506194189"'
```

### Manage cron

```bash
ssh openclaw "openclaw cron list"
ssh openclaw -t "openclaw cron run <jobId>"
ssh openclaw "openclaw cron remove <jobId>"
```

## AWS Infrastructure

### Instance Details

| Property | Value |
|----------|-------|
| Name | openclaw-bogota |
| Region | us-east-1a |
| Blueprint | Ubuntu 24.04 |
| Bundle | small_3_0 (2GB RAM) |
| Static IP | 3.81.232.116 (openclaw-ip) |
| Monthly Cost | $10 |
| AWS Profile | `personal` |

### AWS CLI Commands

```bash
# Check instance
aws lightsail get-instance --profile personal --instance-name openclaw-bogota

# Reboot instance
aws lightsail reboot-instance --profile personal --instance-name openclaw-bogota

# Stop (saves cost when not needed)
aws lightsail stop-instance --profile personal --instance-name openclaw-bogota

# Start
aws lightsail start-instance --profile personal --instance-name openclaw-bogota

# Delete (permanent!)
aws lightsail delete-instance --profile personal --instance-name openclaw-bogota
aws lightsail release-static-ip --profile personal --static-ip-name openclaw-ip
```

## Server Software Stack

| Component | Version | Purpose |
|-----------|---------|---------|
| Ubuntu | 24.04 | OS |
| Node.js | 24.14.0 | Runtime |
| OpenClaw | 2026.3.13 | AI gateway |
| Chromium | 145.0.7632.6 | Headless browser (Playwright) |
| Swap | 2 GB | Prevents Chromium OOM |

## OpenClaw Config (server: ~/.openclaw/openclaw.json)

Key settings:

```json5
{
  browser: { headless: true, noSandbox: true },
  agents: {
    defaults: {
      model: {
        primary: "anthropic/claude-haiku-4-5",
        fallbacks: []
      }
    }
  },
  channels: {
    whatsapp: {
      dmPolicy: "allowlist",
      allowFrom: ["+573506194189"],
      groupPolicy: "disabled"
    }
  },
  gateway: { mode: "local" }
}
```

## Known Limitations

| Issue | Cause | Workaround |
|-------|-------|------------|
| MercadoLibre blocked | AWS IP on datacenter blocklist | Use MercadoLibre API, or run on residential IP |
| Facebook Marketplace blocked | Requires login + blocks datacenter IPs | Run on residential IP, or skip |
| Rate limits on free tiers | Groq/Gemini per-minute caps | Wait 1-2 min between queries, or use Anthropic |
| New Anthropic accounts | Low initial rate limits | Limits increase as account ages |
| WhatsApp session expiry | Linked devices timeout after ~14 days idle | Daily cron keeps session active |
| Chromium OOM | 2GB RAM is tight | 2GB swap configured as buffer |

## Troubleshooting

### Gateway won't start

```bash
ssh openclaw "sudo journalctl -u openclaw --no-pager -n 30"
ssh openclaw "openclaw doctor --fix"
ssh openclaw "sudo systemctl restart openclaw"
```

### Browser won't start

```bash
ssh openclaw "openclaw browser status"
ssh openclaw "openclaw browser start"
# If "no supported browser found":
ssh openclaw "which chromium-browser && chromium-browser --version"
```

### WhatsApp disconnected

```bash
ssh openclaw "openclaw channels status"
# If disconnected, re-link:
ssh openclaw -t "openclaw channels login --channel whatsapp"
# Scan QR with phone → WhatsApp → Linked Devices → Link a Device
```

### All models failing

```bash
# Check which model is configured
ssh openclaw "openclaw config get agents.defaults.model.primary"

# Test API key directly
ssh openclaw 'curl -s https://api.anthropic.com/v1/messages \
  -H "Content-Type: application/json" \
  -H "x-api-key: $(grep ANTHROPIC_API_KEY ~/.openclaw/.env | cut -d= -f2)" \
  -H "anthropic-version: 2023-06-01" \
  -d "{\"model\":\"claude-haiku-4-5-20241001\",\"max_tokens\":10,\"messages\":[{\"role\":\"user\",\"content\":\"hi\"}]}"'
```

### Check disk/memory

```bash
ssh openclaw "df -h / && free -h"
```

## Monthly Cost

| Item | Cost |
|------|------|
| AWS Lightsail 2GB | $10 |
| Claude Haiku API (daily use) | $5-15 |
| WhatsApp (Baileys) | Free |
| Groq (fallback) | Free |
| **Total** | **~$15-25** |
