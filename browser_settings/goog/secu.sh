#!/bin/bash
# ============================================================
# 02_chrome_privacy_security.sh
# Applies permanent privacy & security policies to
# Google Chrome on Linux (DEB/APT installs)
# ============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

POLICY_FILENAME="privacy_security.json"
POLICY_DIR="/etc/opt/chrome/policies/managed"

POLICY_JSON='{
  "BlockThirdPartyCookies": true,
  "DefaultCookiesSetting": 4,

  "DnsOverHttpsMode": "secure",
  "DnsOverHttpsTemplates": "https://cloudflare-dns.com/dns-query",

  "HttpsOnlyMode": "force_enabled",
  "SSLErrorOverrideAllowed": false,

  "SafeBrowsingProtectionLevel": 1,

  "DefaultPopupsSetting": 2,
  "DefaultNotificationsSetting": 2,
  "DefaultGeolocationSetting": 2,
  "VideoCaptureAllowed": false,
  "AudioCaptureAllowed": false,
  "DefaultWebBluetoothGuardSetting": 2,
  "DefaultWebUsbGuardSetting": 2,

  "MetricsReportingEnabled": false,
  "SearchSuggestEnabled": false,
  "SpellCheckServiceEnabled": false,
  "UrlKeyedAnonymizedDataCollectionEnabled": false
}'

# --- Header ---
echo ""
echo "============================================"
echo "   Google Chrome — Privacy & Security Policy"
echo "============================================"
echo ""

# --- Detect Chrome ---
if ! command -v google-chrome &>/dev/null && ! command -v google-chrome-stable &>/dev/null; then
  echo -e "${RED}Google Chrome was not detected on this system.${NC}"
  exit 1
fi

echo -e "${GREEN}✓ Google Chrome detected${NC}"
echo ""
echo "This will apply the following permanent settings:"
echo "  • Block third-party cookies"
echo "  • DNS over HTTPS via Cloudflare"
echo "  • Force HTTPS only mode"
echo "  • Block popups, notifications, geolocation"
echo "  • Block camera & microphone requests"
echo "  • Block Bluetooth and USB access"
echo "  • Disable metrics & telemetry reporting"
echo "  • Disable search suggestions (keystroke sending)"
echo "  • Disable spellcheck service"
echo "  • Safe Browsing: standard protection"
echo ""

# --- Confirm ---
read -p "Apply privacy & security policy to Google Chrome? [Y/n]: " CONFIRM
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
echo "All policies should show status OK."
echo ""
echo -e "${YELLOW}To undo:${NC}"
echo "  sudo rm ${POLICY_DIR}/${POLICY_FILENAME}"
echo ""

