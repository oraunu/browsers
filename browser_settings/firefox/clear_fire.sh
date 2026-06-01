#!/bin/bash
# ============================================================
# 01_firefox_clear_on_exit.sh
# Applies SanitizeOnShutdown policy to Firefox on Linux
# Clears all browsing data when Firefox is closed
# ============================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

POLICY_DIR="/etc/firefox/policies"
POLICY_FILE="${POLICY_DIR}/policies.json"

NEW_POLICY='{
  "SanitizeOnShutdown": {
    "Cache": true,
    "Cookies": true,
    "Downloads": true,
    "FormData": true,
    "History": true,
    "Sessions": true,
    "SiteSettings": true,
    "OfflineApps": true,
    "Locked": true
  }
}'

# --- Header ---
echo ""
echo "============================================"
echo "   Firefox — Clear Browsing Data on Exit"
echo "============================================"
echo ""

# --- Detect Firefox ---
if ! command -v firefox &>/dev/null; then
  echo -e "${RED}Firefox was not detected on this system.${NC}"
  exit 1
fi

echo -e "${GREEN}✓ Firefox detected${NC}"
echo ""
echo "This will clear on every close:"
echo "  • Browsing & download history"
echo "  • Cookies"
echo "  • Active logins (sessions)"
echo "  • Cache"
echo "  • Form & search history"
echo "  • Site preferences"
echo "  • Offline website data"
echo ""

# --- Confirm ---
read -p "Apply clear-on-exit policy to Firefox? [Y/n]: " CONFIRM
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
import json, sys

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
  echo "{" | sudo tee "$POLICY_FILE" > /dev/null
  echo '  "policies":' | sudo tee -a "$POLICY_FILE" > /dev/null
  echo "$NEW_POLICY" | sudo tee -a "$POLICY_FILE" > /dev/null
  echo "}" | sudo tee -a "$POLICY_FILE" > /dev/null

  # Rewrite properly as valid JSON using Python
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
echo "Look for: SanitizeOnShutdown — no errors"
echo ""
echo -e "${YELLOW}To undo — remove SanitizeOnShutdown from:${NC}"
echo "  sudo nano $POLICY_FILE"
echo ""

