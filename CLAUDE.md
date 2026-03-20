# OpenClaw Bogota Real Estate Opportunity Finder

## Overview

Autonomous AI agent deployed on AWS Lightsail that scans Bogota real estate listings daily (FincaRaiz + Metrocuadrado), calculates total return (rental yield + appreciation), and sends WhatsApp alerts for properties meeting the 11%+ annual return threshold.

## Architecture

```
AWS Lightsail (Ubuntu 24.04, 2GB RAM, us-east-1, $10/mo)
├── OpenClaw gateway (systemd service, always running)
├── Chromium headless (Playwright, for browsing listing sites)
├── WhatsApp channel (Baileys, outbound alerts)
└── Cron: daily 7AM COT scan
```

## Financial Parameters

- Down payment: 30% of sale price
- Mortgage: 70% at 13.5% annual, 20-year term
- Appreciation: 6% (conservative midpoint of 5-7%)
- Target: >= 11% total annual return on equity
- Currency: COP (Colombian Pesos)
- Closing costs: 2% of sale price

## Phases

Implementation is split into 5 phases. Each phase has its own spec in `specs/`.

| Phase | Description | Spec |
|-------|-------------|------|
| 1 | AWS profile + Lightsail provisioning | `specs/phase-1-aws-infra.md` |
| 2 | Server setup (Node.js, OpenClaw, Chromium) | `specs/phase-2-server-setup.md` |
| 3 | OpenClaw config + skills + agent instructions | `specs/phase-3-agent-config.md` |
| 4 | WhatsApp + cron scheduling | `specs/phase-4-channels-cron.md` |
| 5 | Testing + validation | `specs/phase-5-testing.md` |

## Skills Needed

The agent uses one primary skill defined in `skills/bogota-realestate/SKILL.md`.
See `specs/phase-3-agent-config.md` for the full skill definition.

## Key Files

| File | Location | Purpose |
|------|----------|---------|
| `scripts/setup-server.sh` | Local, SCP'd to server | Bootstrap script: Node.js, OpenClaw, Chromium, swap |
| `scripts/deploy-config.sh` | Local | Deploys all config files to server via SCP + SSH |
| `skills/bogota-realestate/SKILL.md` | Local + server | Real estate analysis skill with financial model |
| `specs/phase-5-testing.md` | Local | Manual test procedures and validation routes |

## Commands Cheat Sheet

```bash
# SSH into server
ssh openclaw

# Check service status
ssh openclaw "sudo systemctl status openclaw"

# View logs
ssh openclaw "openclaw logs --follow"

# Trigger scan manually
ssh openclaw -t "openclaw cron run <jobId>"

# Restart gateway
ssh openclaw "sudo systemctl restart openclaw"
```

## Cost Estimate

| Item | Monthly |
|------|---------|
| Lightsail 2GB | $10 |
| Claude Sonnet API (daily scans) | $15-60 |
| WhatsApp (Baileys) | Free |
| **Total** | **~$25-70** |
