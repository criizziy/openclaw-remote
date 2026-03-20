# Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        YOUR PHONE (WhatsApp)                           │
│                         +573506194189                                  │
└─────────────────────┬───────────────────────────┬───────────────────────┘
                      │  You send:                │  You receive:
                      │  "Busca en Chapinero"     │  "OPORTUNIDAD: Apto
                      │                           │   en Chapinero, 14.2%
                      ▼                           │   retorno..."
┌─────────────────────────────────────────────────┴───────────────────────┐
│                                                                         │
│                    AWS LIGHTSAIL (3.81.232.116)                         │
│                    Ubuntu 24.04 · 2GB RAM · $10/mo                     │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────────┐  │
│  │                     OPENCLAW GATEWAY                              │  │
│  │                   (systemd service, always on)                    │  │
│  │                                                                   │  │
│  │  ┌─────────────┐   ┌──────────────┐   ┌───────────────────────┐  │  │
│  │  │  WhatsApp    │   │  Cron        │   │  Session Manager      │  │  │
│  │  │  Channel     │   │  Scheduler   │   │                       │  │  │
│  │  │             │   │              │   │  Tracks conversations │  │  │
│  │  │  Receives &  │   │  Fires daily │   │  per sender           │  │  │
│  │  │  sends msgs  │   │  at 7AM COT  │   │  /new to reset       │  │  │
│  │  └──────┬──────┘   └──────┬───────┘   └───────────────────────┘  │  │
│  │         │                 │                                       │  │
│  │         ▼                 ▼                                       │  │
│  │  ┌─────────────────────────────────────────────────────────────┐  │  │
│  │  │                    AGENT RUNTIME                            │  │  │
│  │  │                                                             │  │  │
│  │  │  Reads: AGENTS.md (persona + rules)                        │  │  │
│  │  │  Reads: SKILL.md  (financial model + search strategy)      │  │  │
│  │  │  Safety: ONLY messages +573506194189, nothing else          │  │  │
│  │  │                                                             │  │  │
│  │  │  ┌─────────────────────┐    ┌────────────────────────────┐ │  │  │
│  │  │  │  Browser Tool       │    │  Financial Calculator      │ │  │  │
│  │  │  │  (Playwright +      │    │  (in SKILL.md prompt)      │ │  │  │
│  │  │  │   Chromium headless)│    │                            │ │  │  │
│  │  │  │                     │    │  30% down, 13.5% rate     │ │  │  │
│  │  │  │  Navigates:         │    │  20yr mortgage, 6% appn   │ │  │  │
│  │  │  │  - fincaraiz.com.co │    │  Target: >= 11% ROE       │ │  │  │
│  │  │  │  - metrocuadrado.com│    │                            │ │  │  │
│  │  │  └──────────┬──────────┘    └─────────────┬──────────────┘ │  │  │
│  │  │             │                             │                │  │  │
│  │  │             │  listings + rental data      │  return calc   │  │  │
│  │  │             └──────────────┬───────────────┘                │  │  │
│  │  │                            │                                │  │  │
│  │  └────────────────────────────┼────────────────────────────────┘  │  │
│  │                               │                                   │  │
│  └───────────────────────────────┼───────────────────────────────────┘  │
│                                  │                                      │
└──────────────────────────────────┼──────────────────────────────────────┘
                                   │
                    All "thinking"  │  sends prompt + page content
                    happens here    │  receives analysis + response
                                   ▼
                  ┌──────────────────────────────┐
                  │                              │
                  │     ANTHROPIC API            │
                  │     (api.anthropic.com)      │
                  │                              │
                  │     Claude Sonnet 4.6        │
                  │                              │
                  │  This is the "brain":        │
                  │  - Decides what to search    │
                  │  - Reads page HTML           │
                  │  - Picks comparable rentals  │
                  │  - Runs financial formulas   │
                  │  - Writes Spanish report     │
                  │                              │
                  │  Cost: ~$1.50-3.00/scan      │
                  │                              │
                  └──────────────────────────────┘


═══════════════════════════════════════════════════════════════
                      TYPICAL FLOW
═══════════════════════════════════════════════════════════════

 7:00 AM COT ──► Cron fires
                    │
                    ▼
              Gateway sends prompt to Agent Runtime:
              "Run bogota_realestate_scanner skill..."
                    │
                    ▼
              Agent calls Anthropic API with SKILL.md instructions
                    │
                    ▼
              Claude says: "I'll search fincaraiz.com.co for
              apartments for sale in Bogota"
                    │
                    ▼
              Agent opens Chromium ──► browses fincaraiz.com.co
                    │                  finds 15 sale listings
                    ▼
              Page content sent to Claude API
              Claude picks 10 promising ones
                    │
                    ▼
              Agent browses rental listings in same barrios
                    │
                    ▼
              Rental data sent to Claude API
              Claude runs financial model on each:
                    │
                    │   Sale: $380M COP, Rent: $2.5M/mo
                    │   Down: $114M, Mortgage: $266M
                    │   Monthly payment: $3.4M
                    │   Net cash flow: -$18M/yr
                    │   Appreciation: +$22.8M/yr
                    │   ROE = 4.2% ← skip
                    │
                    │   Sale: $290M COP, Rent: $2.3M/mo
                    │   ...
                    │   ROE = 12.1% ← ALERT!
                    │
                    ▼
              Claude formats Spanish report
                    │
                    ▼
              Gateway sends WhatsApp message ──► Your phone
              "OPORTUNIDAD ENCONTRADA: Apto en Teusaquillo..."
```
