#!/usr/bin/env bash
set -euo pipefail

echo "=== Updating system ==="
sudo apt-get update && sudo apt-get upgrade -y

echo "=== Installing Node.js 24 ==="
curl -fsSL https://deb.nodesource.com/setup_24.x | sudo -E bash -
sudo apt-get install -y nodejs

echo "=== Installing system deps for headless Chromium ==="
sudo apt-get install -y \
  libnss3 libatk1.0-0t64 libatk-bridge2.0-0t64 libcups2t64 \
  libdrm2 libxkbcommon0 libxcomposite1 libxdamage1 \
  libxrandr2 libgbm1 libpango-1.0-0 libasound2t64 \
  libxshmfence1 fonts-liberation

echo "=== Installing OpenClaw ==="
curl -fsSL https://get.openclaw.ai | bash
export PATH="$HOME/.openclaw/bin:$PATH"

echo "=== Running OpenClaw setup ==="
openclaw setup

echo "=== Installing Playwright Chromium ==="
npx playwright install chromium

echo "=== Setting up 2GB swap ==="
if [ ! -f /swapfile ]; then
  sudo fallocate -l 2G /swapfile
  sudo chmod 600 /swapfile
  sudo mkswap /swapfile
  sudo swapon /swapfile
  echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab
  echo "Swap created"
else
  echo "Swap already exists, skipping"
fi

echo ""
echo "=== Verification ==="
echo "Node.js: $(node --version)"
echo "npm: $(npm --version)"
echo "OpenClaw: $(openclaw --version)"
free -h | grep Swap
echo ""
echo "=== Setup complete ==="
