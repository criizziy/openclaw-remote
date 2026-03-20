# Phase 3: OpenClaw Agent Configuration

## Goal

Deploy OpenClaw config, agent instructions, real estate skill, and Anthropic API key to the server. Set up the gateway as a systemd service.

## Prerequisites

- Phase 2 complete: OpenClaw and Chromium installed on server
- Anthropic API key ready

## Step 3.1: Set Anthropic API Key

```bash
ssh openclaw 'echo "export ANTHROPIC_API_KEY=\"sk-ant-...\"" >> ~/.bashrc && source ~/.bashrc'
```

### Test Route

```bash
ssh openclaw 'source ~/.bashrc && echo $ANTHROPIC_API_KEY | head -c 10'
```

Expected: `sk-ant-api` (first 10 chars)

## Step 3.2: Deploy openclaw.json

Deploy to `~/.openclaw/openclaw.json` on server:

```json5
{
  agent: {
    model: "anthropic/claude-sonnet-4-6",
    workspace: "~/.openclaw/workspace",
    thinkingDefault: "high",
    timeoutSeconds: 1800,
  },
  channels: {
    whatsapp: {
      dmPolicy: "allowlist",
      allowFrom: ["+57XXXXXXXXXX"],  // fill in when WhatsApp number is ready
    },
  },
  session: {
    scope: "per-sender",
    resetTriggers: ["/new", "/reset"],
  },
  tools: {
    browser: { enabled: true },
  },
}
```

## Step 3.3: Deploy AGENTS.md

Deploy to `~/.openclaw/workspace/AGENTS.md` on server:

```markdown
# Real Estate Investment Agent - Bogota

You are a real estate investment analyst specialized in the Bogota, Colombia market.

## Primary Mission
Find properties for sale in Bogota with a total annual return >= 11% (combining rental
yield and appreciation), considering a 30% down payment and 13-14% mortgage rate.

## Data Sources
- fincaraiz.com.co (primary)
- metrocuadrado.com (secondary)

## When scanning (triggered by cron)
1. Use the browser tool to search both platforms
2. Apply the financial model from the bogota_realestate_scanner skill
3. Only report properties that meet the 11% return threshold
4. Send results via the current chat/channel

## When user asks questions
- Answer questions about specific properties, neighborhoods, or the financial model
- You can re-run analysis on demand if asked
- Explain your calculations if asked

## Language
Respond in Spanish when reporting opportunities. Respond in the user's language for questions.
```

## Step 3.4: Deploy Real Estate Skill

Deploy to `~/.openclaw/workspace/skills/bogota-realestate/SKILL.md` on server.

The full skill file is maintained locally at `skills/bogota-realestate/SKILL.md` and contains:

- **Search Process**: How to browse FincaRaiz and Metrocuadrado
- **Financial Model**: All inputs, costs, and return calculation formulas
- **Output Format**: Spanish-language property opportunity cards
- **Strategy**: Prioritization rules (estrato 3-5, below-market price/m2, max 20 listings)

Key formulas:
- Effective Annual Rent = Monthly Rent x 12 x (1 - 0.08 vacancy) x (1 - 0.05 maintenance)
- Annual Costs = Mortgage Payments + Predial (0.8% of 70% sale price) + Insurance (0.3%) + Admin x 12
- Net Cash Flow = Effective Rent - Annual Costs
- Appreciation = Sale Price x 0.06
- Return on Equity = (Net Cash Flow + Appreciation) / (30% down + 2% closing costs)
- **Target: >= 11%**

## Step 3.5: Create systemd Service

```bash
ssh openclaw 'sudo tee /etc/systemd/system/openclaw.service > /dev/null <<EOF
[Unit]
Description=OpenClaw Gateway
After=network.target

[Service]
Type=simple
User=ubuntu
Environment=PATH=/home/ubuntu/.openclaw/bin:/usr/local/bin:/usr/bin:/bin
Environment=ANTHROPIC_API_KEY=sk-ant-...
WorkingDirectory=/home/ubuntu
ExecStart=/home/ubuntu/.openclaw/bin/openclaw gateway
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF'

ssh openclaw "sudo systemctl daemon-reload && sudo systemctl enable openclaw && sudo systemctl start openclaw"
```

### Test Routes

**Service running:**
```bash
ssh openclaw "sudo systemctl status openclaw"
```

Expected: `Active: active (running)`

**Gateway responding:**
```bash
ssh openclaw "openclaw logs 2>&1 | tail -5"
```

Expected: log lines showing gateway started, no crash loops

## Deploy Script

All of Step 3 is automated via `scripts/deploy-config.sh`:

```bash
./scripts/deploy-config.sh
```

This script:
1. SCPs config files to the server
2. Creates directory structure on server
3. Restarts the openclaw systemd service
