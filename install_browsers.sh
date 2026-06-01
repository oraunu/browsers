#!/bin/bash
# install-browsers.sh
# Installs Chromium, Google Chrome and Brave
# Supports: Fedora (DNF), Ubuntu/Xubuntu (APT)
# Usage: bash install-browsers.sh

set -e  # exit on any error

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# --- Detect OS ---
if [ -f /etc/os-release ]; then
  . /etc/os-release
  OS_ID="${ID}"
  OS_ID_LIKE="${ID_LIKE:-}"
else
  echo -e "${RED}Cannot detect OS (/etc/os-release not found).${NC}"
  exit 1
fi

echo "============================================"
echo "  Browser Installer"
echo "============================================"
echo ""
echo -e "${CYAN}► Detected OS: ${PRETTY_NAME}${NC}"
echo ""

# --- Detect package manager ---
if echo "${OS_ID} ${OS_ID_LIKE}" | grep -qiE "fedora|rhel|centos"; then
  PKG_MANAGER="dnf"
elif echo "${OS_ID} ${OS_ID_LIKE}" | grep -qiE "ubuntu|debian"; then
  PKG_MANAGER="apt"
else
  echo -e "${RED}Unsupported OS. Only Fedora and Ubuntu/Debian are supported.${NC}"
  exit 1
fi

echo -e "${CYAN}► Package manager: ${PKG_MANAGER}${NC}"
echo ""

# ── 1. CHROMIUM ───────────────────────────────
echo ">>> Installing Chromium..."

if [ "$PKG_MANAGER" = "dnf" ]; then
  sudo dnf install -y chromium
else
  sudo apt-get install -y chromium-browser
fi

echo -e "${GREEN}✔ Chromium installed${NC}"
echo ""

# ── 2. GOOGLE CHROME ──────────────────────────
echo ">>> Installing Google Chrome..."

if [ "$PKG_MANAGER" = "dnf" ]; then
  sudo dnf install -y fedora-workstation-repositories
  sudo dnf config-manager setopt google-chrome.enabled=1
  sudo dnf install -y google-chrome-stable
else
  wget -q -O /tmp/google-chrome-stable.deb \
    https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
  sudo apt-get install -y /tmp/google-chrome-stable.deb
  rm /tmp/google-chrome-stable.deb
fi

echo -e "${GREEN}✔ Google Chrome installed${NC}"
echo ""

# ── 3. BRAVE ──────────────────────────────────
echo ">>> Installing Brave..."

if [ "$PKG_MANAGER" = "dnf" ]; then
  sudo dnf install -y dnf-plugins-core
  sudo dnf config-manager addrepo \
    --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
  sudo dnf install -y brave-browser
else
  sudo apt-get install -y curl
  sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg \
    https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
  echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg arch=amd64] \
https://brave-browser-apt-release.s3.brave.com/ stable main" \
    | sudo tee /etc/apt/sources.list.d/brave-browser-release.list
  sudo apt-get update
  sudo apt-get install -y brave-browser
fi

echo -e "${GREEN}✔ Brave installed${NC}"
echo ""

echo "============================================"
echo -e "${GREEN}  All browsers installed successfully!${NC}"
echo "============================================"
echo ""
echo "  Chromium      → chromium (Fedora) / chromium-browser (Ubuntu)"
echo "  Google Chrome → google-chrome-stable"
echo "  Brave         → brave-browser"
