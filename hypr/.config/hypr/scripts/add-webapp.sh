#!/bin/bash

# Script to create Chrome web app shortcuts for wofi
# Creates .desktop files with custom icons

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Directories
DESKTOP_DIR="$HOME/.local/share/applications"
ICON_DIR="$HOME/Pictures/webapp-icons"
CHROME_BIN="/usr/bin/google-chrome"

# Create directories if they don't exist
mkdir -p "$DESKTOP_DIR"
mkdir -p "$ICON_DIR"

echo -e "${BLUE}=== Chrome Web App Creator ===${NC}\n"

# Check if Chrome is installed
if [ ! -f "$CHROME_BIN" ]; then
    if [ -f "/usr/bin/chromium" ]; then
        CHROME_BIN="/usr/bin/chromium"
    elif [ -f "/usr/bin/google-chrome-stable" ]; then
        CHROME_BIN="/usr/bin/google-chrome-stable"
    else
        echo -e "${RED}Error: Chrome/Chromium not found!${NC}"
        exit 1
    fi
fi

echo -e "${GREEN}Using browser: $CHROME_BIN${NC}\n"

# Get app name
echo -e "${YELLOW}Enter the app name:${NC}"
read -r APP_NAME

if [ -z "$APP_NAME" ]; then
    echo -e "${RED}Error: App name cannot be empty!${NC}"
    exit 1
fi

# Get URL
echo -e "${YELLOW}Enter the app URL (with https://):${NC}"
read -r APP_URL

if [ -z "$APP_URL" ]; then
    echo -e "${RED}Error: URL cannot be empty!${NC}"
    exit 1
fi

# Validate URL format
if [[ ! "$APP_URL" =~ ^https?:// ]]; then
    echo -e "${YELLOW}Warning: URL doesn't start with http:// or https://${NC}"
    echo -e "${YELLOW}Adding https:// prefix...${NC}"
    APP_URL="https://$APP_URL"
fi

# Get logo URL or file path
echo -e "${YELLOW}Enter the logo URL or file path (supports png/jpg/svg):${NC}"
read -r LOGO_INPUT

if [ -z "$LOGO_INPUT" ]; then
    echo -e "${RED}Error: Logo URL/path cannot be empty!${NC}"
    exit 1
fi

# Create sanitized name for files (remove spaces and special characters)
SANITIZED_NAME=$(echo "$APP_NAME" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9]/-/g' | sed 's/--*/-/g' | sed 's/^-//;s/-$//')

DESKTOP_FILE="$DESKTOP_DIR/webapp-${SANITIZED_NAME}.desktop"

# Check if input is a local file or URL
if [[ "$LOGO_INPUT" =~ ^https?:// ]] || [[ "$LOGO_INPUT" =~ ^ftp:// ]]; then
    # It's a URL - download it
    echo -e "\n${BLUE}Downloading logo from URL...${NC}"
    
    # Determine file extension from URL
    LOGO_EXT="${LOGO_INPUT##*.}"
    # Remove query parameters if present
    LOGO_EXT="${LOGO_EXT%%\?*}"
    
    # Default to png if extension is unclear
    if [ ${#LOGO_EXT} -gt 4 ] || [ -z "$LOGO_EXT" ]; then
        LOGO_EXT="png"
    fi
    
    ICON_PATH="$ICON_DIR/${SANITIZED_NAME}.${LOGO_EXT}"
    
    # Download the logo
    if command -v wget &> /dev/null; then
        wget -q --show-progress -O "$ICON_PATH" "$LOGO_INPUT"
    elif command -v curl &> /dev/null; then
        curl -L -o "$ICON_PATH" "$LOGO_INPUT" --progress-bar
    else
        echo -e "${RED}Error: Neither wget nor curl found. Please install one of them.${NC}"
        exit 1
    fi
    
    # Check if download was successful
    if [ ! -f "$ICON_PATH" ] || [ ! -s "$ICON_PATH" ]; then
        echo -e "${RED}Error: Failed to download logo!${NC}"
        exit 1
    fi
else
    # It's a local file path
    # Expand tilde and resolve path
    LOGO_INPUT="${LOGO_INPUT/#\~/$HOME}"
    LOGO_INPUT="$(realpath -m "$LOGO_INPUT" 2>/dev/null || echo "$LOGO_INPUT")"
    
    if [ ! -f "$LOGO_INPUT" ]; then
        echo -e "${RED}Error: File not found: $LOGO_INPUT${NC}"
        exit 1
    fi
    
    # Check if it's a supported image format
    LOGO_EXT="${LOGO_INPUT##*.}"
    LOGO_EXT_LOWER=$(echo "$LOGO_EXT" | tr '[:upper:]' '[:lower:]')
    
    if [[ ! "$LOGO_EXT_LOWER" =~ ^(png|jpg|jpeg|svg|ico|webp|gif)$ ]]; then
        echo -e "${YELLOW}Warning: File extension '$LOGO_EXT' may not be a supported image format${NC}"
        echo -e "${YELLOW}Supported formats: png, jpg, jpeg, svg, ico, webp, gif${NC}"
        read -p "Continue anyway? (y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 1
        fi
    fi
    
    echo -e "\n${BLUE}Copying logo from local file...${NC}"
    ICON_PATH="$ICON_DIR/${SANITIZED_NAME}.${LOGO_EXT_LOWER}"
    cp "$LOGO_INPUT" "$ICON_PATH"
    
    if [ ! -f "$ICON_PATH" ]; then
        echo -e "${RED}Error: Failed to copy logo file!${NC}"
        exit 1
    fi
fi

# Try to convert to PNG if it's not already (for better compatibility)
if command -v convert &> /dev/null && [ "$LOGO_EXT" != "png" ] && [ "$LOGO_EXT" != "svg" ]; then
    echo -e "${BLUE}Converting icon to PNG for better compatibility...${NC}"
    convert "$ICON_PATH" "$ICON_DIR/${SANITIZED_NAME}.png" 2>/dev/null && \
    rm "$ICON_PATH" && \
    ICON_PATH="$ICON_DIR/${SANITIZED_NAME}.png" || \
    echo -e "${YELLOW}Conversion failed, using original format${NC}"
fi

echo -e "${GREEN}Logo saved to: $ICON_PATH${NC}"

# Create .desktop file
echo -e "\n${BLUE}Creating desktop entry...${NC}"

cat > "$DESKTOP_FILE" << EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=$APP_NAME
Comment=Web App: $APP_NAME
Exec=$CHROME_BIN --app=$APP_URL --class=WebApp-${SANITIZED_NAME}
Icon=$ICON_PATH
Terminal=false
Categories=Network;WebBrowser;
StartupWMClass=WebApp-${SANITIZED_NAME}
StartupNotify=true
EOF

# Make the desktop file executable
chmod +x "$DESKTOP_FILE"

echo -e "${GREEN}Desktop file created: $DESKTOP_FILE${NC}"

# Update desktop database
if command -v update-desktop-database &> /dev/null; then
    echo -e "\n${BLUE}Updating desktop database...${NC}"
    update-desktop-database "$DESKTOP_DIR" 2>/dev/null || true
fi

# Summary
echo -e "\n${GREEN}=== Web App Created Successfully! ===${NC}"
echo -e "${BLUE}Name:${NC} $APP_NAME"
echo -e "${BLUE}URL:${NC} $APP_URL"
echo -e "${BLUE}Icon:${NC} $ICON_PATH"
echo -e "${BLUE}Desktop File:${NC} $DESKTOP_FILE"
echo -e "\n${YELLOW}You can now launch '$APP_NAME' from wofi!${NC}"
echo -e "${YELLOW}If it doesn't appear immediately, try reopening wofi.${NC}\n"
