#!/bin/bash
# ============================================================
# 02_firefox_privacy_security.sh
# Applies permanent privacy & security policies to Firefox
# Merges into existing policies.json if already present
# ============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

POLICY_DIR="/etc/firefox/policies"
POLICY_FILE="${POLICY_DIR}/policies.json"

NEW_POLICY='{
  "DNSOverHTTPS": {
    "Enabled": true,
    "ProviderURL": "https://cloudflare-dns.com/dns-query",
    "Locked": true
  },
  "HttpsOnlyMode": "force_enabled",
  "EnableTrackingProtection": {
    "Value": true,
    "Locked": true,
    "Cryptomining": true,
    "Fingerprinting": true
  },
  "Cookies": {
    "Behavior": "reject-tracker-and-partition-foreign",
    "Locked": true
  },
  "PopupBlocking": {
    "Default": true,
    "Locked": true
  },
  "Permissions": {
    "Location": {
      "BlockNewRequests": true,
      "Locked": true
    },
    "Camera": {
     "BlockNewRequests": true,
     "Locked": false
     },
     "Microphone": {
      "BlockNewRequests": true,
      "Locked": false
      },
      "VirtualReality": {
       "BlockNewRequests": true,
       "Locked": false
       },
    "Notification": {
      "BlockNewRequests": true,
      "Locked": true
    },
    "Autoplay": {
      "Default": "block-audio-video",
      "Locked": true
    }
  },
  "DisableTelemetry": true,
  "DisableFirefoxStudies": true,
  "DisablePocket": true,
  "OfferToSaveLogins": false,
  "PasswordManagerEnabled": false,
  "SearchSuggestEnabled": false
}'

# --- Header ---
echo ""
echo "============================================"
echo "   Firefox — Privacy & Security Policy"
echo "============================================"
echo ""

# --- Detect Firefox ---
if ! command -v firefox &>/dev/null; then
  echo -e "${RED}Firefox was not detected on this system.${NC}"
  exit 1
fi

echo -e "${GREEN}✓ Firefox detected${NC}"
echo ""
echo "This will apply the following permanent settings:"
echo "  • DNS over HTTPS via Cloudflare"
echo "  • Force HTTPS only mode"
echo "  • Enhanced tracking protection (+ cryptomining + fingerprinting)"
echo "  • Block third-party & tracker cookies"
echo "  • Block popups"
echo "  • Block location & notification permission requests"
echo "  • Block autoplay (audio & video)"
echo "  • Disable telemetry & Firefox studies"
echo "  • Disable Pocket"
echo "  • Disable search suggestions (keystroke sending)"
echo "  • Disable password manager prompts"
echo ""

# --- Confirm ---
read -p "Apply privacy & security policy to Firefox? [Y/n]: " CONFIRM
CONFIRM="${CONFIRM:-Y}"
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
  echo "Aborted."
  exit 0
fi
echo ""

# --- Create directory ---
if [ ! -d "$POLICY_DIR" ]; then
  sudo mkdir -p "$POLICY_DIR"
  echo "  Created directory: $POLICY_DIR"
fi

# --- Merge or create policies.json ---
echo -e "${YELLOW}► Writing policy...${NC}"

if [ -f "$POLICY_FILE" ]; then
  # File exists — merge using Python
  echo "  Existing policies.json found — merging..."
  sudo python3 - <<PYEOF
import json

with open("$POLICY_FILE", "r") as f:
    existing = json.load(f)

new_policy = json.loads('''$NEW_POLICY''')

if "policies" not in existing:
    existing["policies"] = {}

existing["policies"].update(new_policy)

with open("$POLICY_FILE", "w") as f:
    json.dump(existing, f, indent=2)

print("  Merged successfully.")
PYEOF
else
  # No file — create fresh
  sudo python3 - <<PYEOF
import json

policy = {"policies": json.loads('''$NEW_POLICY''')}
with open("$POLICY_FILE", "w") as f:
    json.dump(policy, f, indent=2)
PYEOF
fi

sudo chmod 644 "$POLICY_FILE"
echo -e "${GREEN}  ✓ Done: ${POLICY_FILE}${NC}"

# --- Done ---
echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Done! Restart Firefox to apply.          ${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "Verify at: about:policies"
echo "All policies should show with no errors."
echo ""
echo -e "${YELLOW}To undo — edit or remove:${NC}"
echo "  sudo nano $POLICY_FILE"
echo ""

