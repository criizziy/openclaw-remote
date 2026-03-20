# Phase 5: Testing & Validation

## Goal

Verify every component works end-to-end: AWS infra, server software, OpenClaw agent, browser scraping, financial model accuracy, and message delivery.

---

## Test Routes by Phase

Each test below is a command you can run to confirm a specific piece works. Run them in order after each phase.

### Phase 1: AWS Infrastructure

| # | Test | Command | Expected |
|---|------|---------|----------|
| 1.1 | AWS profile works | `aws sts get-caller-identity --profile personal` | Returns your account ID |
| 1.2 | Instance running | `aws lightsail get-instance --profile personal --instance-name openclaw-bogota --query 'instance.state.name' --output text` | `running` |
| 1.3 | Static IP attached | `aws lightsail get-static-ip --profile personal --static-ip-name openclaw-ip --query 'staticIp.isAttached' --output text` | `True` |
| 1.4 | SSH works | `ssh openclaw "echo ok"` | `ok` |

### Phase 2: Server Software

| # | Test | Command | Expected |
|---|------|---------|----------|
| 2.1 | Node.js version | `ssh openclaw "node --version"` | `v24.x.x` |
| 2.2 | OpenClaw installed | `ssh openclaw 'export PATH="$HOME/.openclaw/bin:$PATH" && openclaw --version'` | Version string |
| 2.3 | Chromium launches | `ssh openclaw 'node -e "const{chromium}=require(\"playwright\");(async()=>{const b=await chromium.launch({headless:true});const p=await b.newPage();await p.goto(\"https://example.com\");console.log(await p.title());await b.close()})()"'` | `Example Domain` |
| 2.4 | Swap active | `ssh openclaw "free -h \| grep Swap"` | Non-zero swap |

### Phase 3: Agent Configuration

| # | Test | Command | Expected |
|---|------|---------|----------|
| 3.1 | API key set | `ssh openclaw 'source ~/.bashrc && echo $ANTHROPIC_API_KEY \| head -c 10'` | `sk-ant-api` |
| 3.2 | Config exists | `ssh openclaw "cat ~/.openclaw/openclaw.json \| head -3"` | Shows config start |
| 3.3 | Skill exists | `ssh openclaw "ls ~/.openclaw/workspace/skills/bogota-realestate/SKILL.md"` | File path |
| 3.4 | AGENTS.md exists | `ssh openclaw "head -3 ~/.openclaw/workspace/AGENTS.md"` | Header line |
| 3.5 | Gateway running | `ssh openclaw "sudo systemctl status openclaw \| grep Active"` | `active (running)` |

### Phase 4: Channels & Cron

| # | Test | Command | Expected |
|---|------|---------|----------|
| 4.1 | WhatsApp connected | `ssh openclaw "openclaw channels status"` | `connected` |
| 4.2 | Cron job exists | `ssh openclaw "openclaw cron list"` | Shows daily scan job |
| 4.3 | Manual cron trigger | `ssh openclaw -t "openclaw cron run <jobId>"` | Agent runs, results appear |

---

## Manual End-to-End Tests

### Test A: Browser Can Reach Listing Sites

Verify the browser can load FincaRaiz and Metrocuadrado without being blocked.

```bash
ssh openclaw 'node -e "
const { chromium } = require(\"playwright\");
(async () => {
  const browser = await chromium.launch({ headless: true });
  const page = await browser.newPage();

  // Test FincaRaiz
  await page.goto(\"https://www.fincaraiz.com.co\");
  const fr = await page.title();
  console.log(\"FincaRaiz:\", fr);

  // Test Metrocuadrado
  await page.goto(\"https://www.metrocuadrado.com\");
  const mc = await page.title();
  console.log(\"Metrocuadrado:\", mc);

  await browser.close();
})();
"'
```

Expected: both site titles print without errors. If blocked, consider enabling Firecrawl as fallback.

### Test B: Agent Runs a Targeted Search (no WhatsApp needed)

```bash
ssh openclaw -t 'export PATH="$HOME/.openclaw/bin:$PATH" && \
  openclaw run "Busca 3 apartamentos en venta en Chapinero, Bogotá en fincaraiz.com.co. \
  Para cada uno, busca arriendos comparables en la misma zona. \
  Calcula el retorno total anual usando el modelo financiero del skill bogota_realestate_scanner. \
  Reporta los resultados."'
```

**What to verify:**
- Agent opens the browser and navigates to FincaRaiz
- Finds sale listings with price, area, location
- Finds comparable rentals
- Calculates return using the correct formula
- Output is in Spanish with COP values

### Test C: Financial Model Spot Check

Pick a known property and manually verify the math:

**Example property:**
- Sale price: 400,000,000 COP
- Monthly rent (comparable): 2,200,000 COP
- Admin fee: 400,000 COP/month

**Expected calculation:**
```
Down payment:          120,000,000 COP (30%)
Mortgage:              280,000,000 COP (70%)
Closing costs:           8,000,000 COP (2%)
Total equity:          128,000,000 COP

Monthly mortgage:        3,574,000 COP (13.5%, 20yr amortization)
Annual mortgage:        42,888,000 COP

Effective annual rent:  2,200,000 × 12 × 0.92 × 0.95 = 23,126,400 COP
Property tax:            2,240,000 COP (0.8% of 280M cadastral)
Insurance:               1,200,000 COP (0.3% of 400M)
Admin fees:              4,800,000 COP (400K × 12)

Annual costs:           51,128,000 COP
Net cash flow:         -27,001,600 COP (negative — needs appreciation)

Appreciation:           24,000,000 COP (6% of 400M)
Total annual return:    -3,001,600 COP
Return on equity:       -2.3% ← DOES NOT MEET 11% THRESHOLD
```

If the agent reports this property as meeting the threshold, the financial model has a bug.

### Test D: WhatsApp Delivery (when connected)

1. Send a WhatsApp message to the agent's number: "Hola"
2. Agent should respond (confirms two-way messaging works)
3. Send: "Busca oportunidades de inversión en Usaquén"
4. Agent should run the skill and reply with results

### Test E: Cron Execution

```bash
# Trigger manually
ssh openclaw -t "openclaw cron run <jobId>"

# Watch logs in another terminal
ssh openclaw "openclaw logs --follow"
```

Expected: agent runs scan, sends results to WhatsApp (or logs if WhatsApp not connected).

---

## Monitoring & Ongoing Health

```bash
# Check gateway is alive
ssh openclaw "sudo systemctl status openclaw"

# Check recent logs for errors
ssh openclaw "openclaw logs 2>&1 | tail -20"

# Check disk space (Chromium cache can grow)
ssh openclaw "df -h /"

# Check memory usage
ssh openclaw "free -h"
```

## Known Risks

- **Site blocking**: FincaRaiz/Metrocuadrado may block headless Chromium. Mitigation: enable Firecrawl plugin, or add random delays between requests.
- **Chromium OOM**: On 2GB RAM with swap, Chromium can still OOM under heavy use. Mitigation: limit to 20 listings per scan, close browser between sites.
- **WhatsApp session expiry**: Linked devices can disconnect after ~14 days of inactivity. Mitigation: the daily cron keeps the session active.
- **API cost spikes**: If the agent gets stuck in a loop. Mitigation: `timeoutSeconds: 1800` in config caps each run to 30 minutes.
