#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
SERVER="openclaw"

echo "=== Deploying OpenClaw config to $SERVER ==="

# Create directory structure on server
ssh "$SERVER" "mkdir -p ~/.openclaw/workspace/skills/bogota-realestate"

# Deploy skill file
echo "Deploying SKILL.md..."
scp "$PROJECT_DIR/skills/bogota-realestate/SKILL.md" \
  "$SERVER:~/.openclaw/workspace/skills/bogota-realestate/SKILL.md"

# Deploy AGENTS.md
echo "Deploying AGENTS.md..."
scp "$PROJECT_DIR/config/AGENTS.md" "$SERVER:~/.openclaw/workspace/AGENTS.md"

# Deploy .env (API keys)
echo "Deploying .env..."
scp "$PROJECT_DIR/.env" "$SERVER:~/.openclaw/.env"

# Deploy openclaw.json
echo "Deploying openclaw.json..."
scp "$PROJECT_DIR/config/openclaw.json" "$SERVER:~/.openclaw/openclaw.json"

# Deploy systemd service
echo "Deploying systemd service..."
scp "$PROJECT_DIR/config/openclaw.service" "$SERVER:/tmp/openclaw.service"
ssh "$SERVER" "sudo mv /tmp/openclaw.service /etc/systemd/system/openclaw.service && \
  sudo systemctl daemon-reload && \
  sudo systemctl enable openclaw && \
  sudo systemctl restart openclaw"

echo ""
echo "=== Verifying ==="
ssh "$SERVER" "sudo systemctl status openclaw | head -5"
echo ""
echo "=== Deploy complete ==="
