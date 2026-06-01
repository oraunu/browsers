#!/bin/bash

# ==============================================================================
# CONFIGURATION: Change these to point to your GitHub repository
# ==============================================================================
GITHUB_USER="oraunu"
GITHUB_REPO="svg"
GITHUB_BRANCH="main" # e.g., main or master

# System Destination Paths
APP_DIR="$HOME/.local/share/applications"
ICON_DIR="$HOME/.local/bin/cucu"

# Color formatting for terminal output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}==================================================${NC}"
echo -e "${BLUE}     Brave Isolated WebApp Automation Script       ${NC}"
echo -e "${BLUE}==================================================${NC}"

# Ensure system directories exist
mkdir -p "$APP_DIR"
mkdir -p "$ICON_DIR"

# ------------------------------------------------------------------------------
# Core Function to Build the WebApp
# Arguments:
#   1: Slug (lowercase string used for folders/icons)
#   2: Display Name (The text visible in your application menu)
#   3: Web URL (The address of the platform)
#   4: System Class (CamelCase name used for the window manager match)
# ------------------------------------------------------------------------------
create_webapp() {
    local slug="$1"
    local name="$2"
    local url="$3"
    local class_name="Brave$4"
    local desktop_file="$APP_DIR/${class_name}.desktop"
    local icon_file="$ICON_DIR/${slug}.svg"

    echo -e "\n${YELLOW}► Setting up: ${name}...${NC}"

    # 1. Download the high-res SVG icon from your GitHub
    local raw_url="https://raw.githubusercontent.com/${GITHUB_USER}/${GITHUB_REPO}/${GITHUB_BRANCH}/${slug}.svg"
    echo "   Downloading icon from GitHub..."
    curl -sL "$raw_url" -o "$icon_file"

    # Quick sanity check: Verify if the download didn't return a 404 text file
    if [ ! -s "$icon_file" ] || grep -q "404" "$icon_file"; then
        echo -e "   [Warning] Could not pull '${slug}.svg' from GitHub. Using a fallback empty placeholder."
        rm -f "$icon_file"
        touch "$icon_file"
    fi

    # 2. Write the bulletproof .desktop entry file
    cat << EOF > "$desktop_file"
[Desktop Entry]
Version=1.0
Type=Application
Terminal=false
Name=${name}
Exec=brave-browser --app=${url} --user-data-dir=${HOME}/.config/testDelete-brave-${slug} --ozone-platform=x11 --class=${class_name}
Icon=${icon_file}
StartupWMClass=${class_name}
Comment=Isolated web app container for ${name}
Categories=Network;InstantMessaging;Office;
EOF

}

# ==============================================================================
# APPLICATIONS LIST: Edit, add, or remove items here as needed
# Syntax: create_webapp "slug" "Display Name" "URL" "Class"
# ==============================================================================

#create_webapp "whatsapp" "WhatsApp" "https://web.whatsapp.com" "WhatsApp"
#create_webapp "telegram" "Telegram" "https://web.telegram.org" "Telegram"
create_webapp "claude" "Claud" "https://claude.ai" "Claude"
create_webapp "gemini" "Jemini" "https://gemini.google.com" "Gemini"

# ==============================================================================
# FINALIZE ENVIRONMENT
# ==============================================================================
echo -e "\n${YELLOW}► Refreshing system desktop shortcut engine...${NC}"
update-desktop-database "$APP_DIR"

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}   Done! All applications deployed successfully.  ${NC}"
echo -e "${GREEN}==================================================${NC}"
