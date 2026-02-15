#!/bin/bash

# Waybar launcher script with multi-monitor support
# Usage: waybar.sh [single|dual]

MODE="$1"
CONFIG_DIR="$HOME/.config/waybar"

# Kill any existing waybar instances
killall waybar 2>/dev/null

# Wait a moment for processes to terminate
sleep 0.5

# Determine mode if not specified
if [ -z "$MODE" ]; then
    # Auto-detect based on number of monitors
    num_monitors=$(hyprctl monitors -j | jq '. | length')
    if [ "$num_monitors" -gt 1 ]; then
        MODE="dual"
    else
        MODE="single"
    fi
fi

# Start waybar with appropriate configuration
case "$MODE" in
    single)
        # Single monitor - one Waybar with all workspaces
        waybar -c "$CONFIG_DIR/config-single" &
        ;;
    dual)
        # Dual monitor - separate Waybar on each screen
        # Laptop monitor gets minimal Waybar (workspace 1 only)
        waybar -c "$CONFIG_DIR/config-dual-laptop" &
        
        # External monitor gets full Waybar (workspaces 2-10)
        waybar -c "$CONFIG_DIR/config-dual-external" &
        ;;
    *)
        # Default fallback
        waybar &
        ;;
esac
