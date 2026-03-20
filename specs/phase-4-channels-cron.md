# Phase 4: WhatsApp Channel + Cron Scheduling

## Goal

Link a WhatsApp number to the agent and set up the daily 7 AM scan cron job.

**Status: DEFERRED** — waiting for a dedicated WhatsApp number.

## Prerequisites

- Phase 3 complete: OpenClaw gateway running as systemd service
- A dedicated SIM/phone number for the agent (separate from personal WhatsApp)

## Step 4.1: Link WhatsApp

```bash
ssh openclaw -t "openclaw channels login --channel whatsapp"
```

This shows a QR code in the terminal. Scan it with the agent's phone (WhatsApp → Linked Devices → Link a Device).

### Test Route

```bash
ssh openclaw "openclaw channels status"
```

Expected: WhatsApp channel shows `connected`

## Step 4.2: Update Allowlist

Edit `~/.openclaw/openclaw.json` on server — replace `+57XXXXXXXXXX` with your personal WhatsApp number (the one that RECEIVES alerts):

```json5
channels: {
  whatsapp: {
    dmPolicy: "allowlist",
    allowFrom: ["+573XXXXXXXXX"],  // your personal number, E.164 format
  },
},
```

Restart gateway:
```bash
ssh openclaw "sudo systemctl restart openclaw"
```

## Step 4.3: Add Cron Job

```bash
ssh openclaw -t 'openclaw cron add \
  --name "Scan Bogota Real Estate" \
  --cron "0 7 * * *" \
  --tz "America/Bogota" \
  --session isolated \
  --message "Run the bogota_realestate_scanner skill. Search FincaRaiz and Metrocuadrado for properties for sale in Bogota. Compare with rental prices. Calculate total return. Report any properties with >= 11% total annual return on equity." \
  --announce \
  --channel whatsapp \
  --to "user:+573XXXXXXXXX"'
```

### Test Route

```bash
ssh openclaw "openclaw cron list"
```

Expected: shows "Scan Bogota Real Estate" with schedule `0 7 * * *`

## Step 4.4: Test Cron Manually

```bash
# Get job ID from cron list output
ssh openclaw -t "openclaw cron run <jobId>"
```

### Test Route

1. Check logs: `ssh openclaw "openclaw logs --follow"`
2. Check WhatsApp: you should receive a message with results (or "no properties found" if none meet threshold)

## Without WhatsApp (interim testing)

Until WhatsApp is linked, you can test the agent directly via SSH:

```bash
ssh openclaw -t 'export PATH="$HOME/.openclaw/bin:$PATH" && \
  openclaw run "Busca oportunidades de inversión en Chapinero, Bogotá"'
```

This runs the agent interactively and prints results to terminal.
