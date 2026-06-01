#!/bin/bash
# ============================================================
# 01_chromium_clear_on_exit.sh
# Applies the ClearBrowsingDataOnExitList policy to
# Chromium on Linux
# Supports: Fedora (DNF), Ubuntu/Xubuntu (APT + Snap)
# ============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

POLICY_FILENAME="clear_on_exit.json"

POLICY_JSON='{
  "ClearBrowsingDataOnExitList": [
    "browsing_history",
    "download_history",
    "cookies_and_other_site_data",
    "cached_images_and_files",
    "autofill",
    "site_settings",
    "hosted_app_data"
  ]
}'

# --- Header ---
echo ""
echo "============================================"
echo "   Chromium — Clear Browsing Data on Exit"
echo "============================================"
echo ""

# --- Detect OS ---
if [ -f /etc/os-release ]; then
  . /etc/os-release
  OS_ID="${ID}"
  OS_ID_LIKE="${ID_LIKE:-}"
else
  echo -e "${RED}Cannot detect OS (/etc/os-release not found).${NC}"
  exit 1
fi

echo -e "${CYAN}► Detected OS: ${PRETTY_NAME}${NC}"

# --- Detect Chromium install type and set policy dir ---
if command -v chromium &>/dev/null || command -v chromium-browser &>/dev/null; then

  # Check if running as snap
  if snap list chromium &>/dev/null 2>&1; then
    POLICY_DIR="/var/snap/chromium/current/etc/chromium/policies/managed"
    INSTALL_TYPE="snap"

  # Fedora / RPM-based
  elif echo "${OS_ID} ${OS_ID_LIKE}" | grep -qiE "fedora|rhel|centos"; then
    POLICY_DIR="/etc/chromium/policies/managed"
    INSTALL_TYPE="rpm"

  # Ubuntu/Debian APT (non-snap)
  elif echo "${OS_ID} ${OS_ID_LIKE}" | grep -qiE "ubuntu|debian"; then
    POLICY_DIR="/etc/chromium-browser/policies/managed"
    INSTALL_TYPE="deb"

  # Fallback
  else
    POLICY_DIR="/etc/chromium/policies/managed"
    INSTALL_TYPE="unknown"
  fi

else
  echo -e "${RED}Chromium was not detected on this system.${NC}"
  exit 1
fi

echo -e "${GREEN}✓ Chromium detected (${INSTALL_TYPE})${NC}"
echo -e "${CYAN}  Policy directory: ${POLICY_DIR}${NC}"
echo ""

# --- Confirm ---
read -p "Apply clear-on-exit policy to Chromium? [Y/n]: " CONFIRM
CONFIRM="${CONFIRM:-Y}"
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
  echo "Aborted."
  exit 0
fi
echo ""

# --- Apply ---
echo -e "${YELLOW}► Applying policy...${NC}"

if [ ! -d "$POLICY_DIR" ]; then
  sudo mkdir -p "$POLICY_DIR"
  echo "  Created directory: $POLICY_DIR"
fi

echo "$POLICY_JSON" | sudo tee "${POLICY_DIR}/${POLICY_FILENAME}" > /dev/null
sudo chmod 644 "${POLICY_DIR}/${POLICY_FILENAME}"

echo -e "${GREEN}  ✓ Done: ${POLICY_DIR}/${POLICY_FILENAME}${NC}"

# --- Done ---
echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Done! Restart Chromium to apply.        ${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "Verify at: chromium://policy"
echo "Look for: ClearBrowsingDataOnExitList — status OK"
echo ""
echo -e "${YELLOW}To undo:${NC}"
echo "  sudo rm ${POLICY_DIR}/${POLICY_FILENAME}"
echo ""
