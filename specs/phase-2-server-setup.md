# Phase 2: Server Setup

## Goal

Install Node.js 24, OpenClaw, Playwright Chromium, and configure swap on the Lightsail instance.

## Prerequisites

- Phase 1 complete: `ssh openclaw` connects successfully

## Step 2.1: Create Setup Script

Create `scripts/setup-server.sh` locally with:

- System update
- Node.js 24 (via NodeSource)
- System dependencies for headless Chromium
- OpenClaw installation
- Playwright Chromium browser
- 2GB swap file (helps Chromium on 2GB RAM)

## Step 2.2: Deploy and Run

```bash
scp scripts/setup-server.sh openclaw:~/setup.sh
ssh openclaw "chmod +x ~/setup.sh && ~/setup.sh"
```

## Test Routes

### Node.js installed

```bash
ssh openclaw "node --version"
```

Expected: `v24.x.x`

### OpenClaw installed

```bash
ssh openclaw 'export PATH="$HOME/.openclaw/bin:$PATH" && openclaw --version'
```

Expected: version string (e.g., `0.x.x`)

### Chromium works

```bash
ssh openclaw 'npx playwright install --dry-run chromium 2>&1 | head -5'
```

Or test headless:

```bash
ssh openclaw 'node -e "
const { chromium } = require(\"playwright\");
(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();
  await page.goto(\"https://example.com\");
  console.log(await page.title());
  await browser.close();
})();
"'
```

Expected: `Example Domain`

### Swap active

```bash
ssh openclaw "free -h | grep Swap"
```

Expected: `Swap: 2.0Gi` (or similar, non-zero)

## Troubleshooting

- If Chromium fails with missing libs: `sudo apt-get install -y libnss3 libatk1.0-0t64 libatk-bridge2.0-0t64 libgbm1`
- If OpenClaw install script fails: check Node version (`node --version` must be >= 22.16)
- If out of memory during Chromium install: verify swap is active
