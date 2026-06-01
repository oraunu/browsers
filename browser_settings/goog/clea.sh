#!/bin/bash
# ============================================================
# 01_chrome_clear_on_exit.sh
# Applies the ClearBrowsingDataOnExitList policy to
# Google Chrome on Linux (DEB/APT installs)
# ============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

POLICY_FILENAME="clear_on_exit.json"
POLICY_DIR="/etc/opt/chrome/policies/managed"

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
echo "   Google Chrome — Clear Browsing Data on Exit"
echo "============================================"
echo ""

# --- Detect Chrome ---
if ! command -v google-chrome &>/dev/null && ! command -v google-chrome-stable &>/dev/null; then
  echo -e "${RED}Google Chrome was not detected on this system.${NC}"
  exit 1
fi

echo -e "${GREEN}✓ Google Chrome detected${NC}"
echo ""

# --- Confirm ---
read -p "Apply clear-on-exit policy to Google Chrome? [Y/n]: " CONFIRM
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
echo -e "${GREEN}  Done! Restart Chrome to apply.          ${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "Verify at: chrome://policy"
echo "Look for: ClearBrowsingDataOnExitList — status OK"
echo ""
echo -e "${YELLOW}To undo:${NC}"
echo "  sudo rm ${POLICY_DIR}/${POLICY_FILENAME}"
echo ""

