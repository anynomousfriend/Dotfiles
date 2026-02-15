#!/bin/bash

# Auto-reload Hyprland config when hyprland.conf is saved

CONFIG_FILE="$HOME/.config/hypr/hyprland.conf"

# Check if inotifywait is available
if ! command -v inotifywait &> /dev/null; then
    notify-send "Auto-reload" "inotifywait not found"
    exit 1
fi

notify-send "Hyprland Auto-reload" "Watching for config changes..."

# Watch for file modifications
inotifywait -m -e close_write "$CONFIG_FILE" | while read -r directory events filename; do
    notify-send "Hyprland" "Config changed - reloading..."
    hyprctl reload
    notify-send "Hyprland" "Config reloaded ✓"
done
