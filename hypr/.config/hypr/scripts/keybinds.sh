#!/bin/bash
# Keybindings Cheatsheet - Shows all Hyprland keybinds in wofi

CONFIG_FILE="$HOME/.config/hypr/hyprland.conf"

# Check if config exists
if [ ! -f "$CONFIG_FILE" ]; then
    notify-send "Keybinds" "Config file not found!"
    exit 1
fi

# Parse keybindings from hyprland.conf
# Extract bind and bindm lines, clean them up
keybinds=$(grep -E "^bind" "$CONFIG_FILE" | \
           grep -vE "^\s*#" | \
           sed 's/^bind = //g' | \
           sed 's/^bindm = //g' | \
           sed 's/^bindel = //g' | \
           sed 's/^bindl = //g' | \
           sed 's/, exec, / → /g' | \
           sed 's/, workspace, / → Workspace /g' | \
           sed 's/, movetoworkspace, / → Move to Workspace /g' | \
           sed 's/, movefocus, / → Focus /g' | \
           sed 's/, resizeactive, / → Resize /g' | \
           sed 's/, killactive/ → Kill Window/g' | \
           sed 's/, togglefloating/ → Toggle Float/g' | \
           sed 's/, togglesplit/ → Toggle Split/g' | \
           sed 's/, pseudo/ → Pseudo Tile/g' | \
           sed 's/, exit/ → Exit Hyprland/g' | \
           sed 's/$mainMod/Super/g' | \
           sed 's/SHIFT/Shift/g' | \
           sed 's/CTRL/Ctrl/g' | \
           sed 's/ALT/Alt/g' | \
           sed 's/RETURN/Enter/g' | \
           sed 's/SPACE/Space/g' | \
           sed 's/PRINT/PrintScreen/g' | \
           sed 's/, /   /g' | \
           column -t -s '→' | \
           awk '{printf "%-40s %s\n", $1, substr($0, index($0,$2))}')

# Show in wofi
echo "$keybinds" | wofi --dmenu --prompt "Keybindings Cheatsheet" --width 900 --height 600 --insensitive
