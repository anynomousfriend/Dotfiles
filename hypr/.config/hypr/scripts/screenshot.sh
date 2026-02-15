#!/bin/bash

# Screenshot script using grim + slurp + satty
# Modes: area, fullscreen, window

SCREENSHOT_DIR="$HOME/Pictures/Screenshots"
TEMP_FILE="/tmp/screenshot-$(date +%Y%m%d-%H%M%S).png"

# Create screenshots directory if it doesn't exist
mkdir -p "$SCREENSHOT_DIR"

case "$1" in
    area)
        # Select area with slurp, capture with grim, edit with satty
        slurp | grim -g - "$TEMP_FILE"
        
        if [ -f "$TEMP_FILE" ]; then
            satty -f "$TEMP_FILE" --output-filename "$SCREENSHOT_DIR/screenshot-$(date +%Y%m%d-%H%M%S).png" --early-exit
        fi
        ;;
        
    fullscreen)
        # Capture entire screen, edit with satty
        grim "$TEMP_FILE"
        
        if [ -f "$TEMP_FILE" ]; then
            satty -f "$TEMP_FILE" --output-filename "$SCREENSHOT_DIR/screenshot-$(date +%Y%m%d-%H%M%S).png" --early-exit
        fi
        ;;
        
    window)
        # Capture active window
        # Get active window geometry from hyprctl
        WINDOW_INFO=$(hyprctl -j activewindow)
        
        # Extract position and size
        X=$(echo "$WINDOW_INFO" | jq -r '.at[0]')
        Y=$(echo "$WINDOW_INFO" | jq -r '.at[1]')
        W=$(echo "$WINDOW_INFO" | jq -r '.size[0]')
        H=$(echo "$WINDOW_INFO" | jq -r '.size[1]')
        
        # Capture the window area
        grim -g "${X},${Y} ${W}x${H}" "$TEMP_FILE"
        
        if [ -f "$TEMP_FILE" ]; then
            satty -f "$TEMP_FILE" --output-filename "$SCREENSHOT_DIR/screenshot-$(date +%Y%m%d-%H%M%S).png" --early-exit
        fi
        ;;
        
    *)
        echo "Usage: $0 {area|fullscreen|window}"
        echo "  area       - Select area to screenshot"
        echo "  fullscreen - Screenshot entire screen"
        echo "  window     - Screenshot active window"
        exit 1
        ;;
esac

# Clean up temp file if it still exists
rm -f "$TEMP_FILE"
