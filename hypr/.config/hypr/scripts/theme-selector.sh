#!/usr/bin/env bash

# Directory containing themes
THEME_DIR="$HOME/.config/themes"

# Check if theme directory exists
if [ ! -d "$THEME_DIR" ]; then
    notify-send "Theme Switcher" "Theme directory $THEME_DIR not found!" -u critical
    exit 1
fi

# Get list of themes (directories in THEME_DIR)
# exclude 'active' symlink if it exists
THEMES=$(ls -ld "$THEME_DIR"/* | grep "^d" | awk '{print $NF}' | xargs -n 1 basename | grep -v "^active$")

if [ -z "$THEMES" ]; then
    notify-send "Theme Switcher" "No themes found in $THEME_DIR!" -u critical
    exit 1
fi

# Use wofi to prompt for theme selection
SELECTED_THEME=$(echo "$THEMES" | wofi --drun-display-format "{name}" --show dmenu -i -p "Select Theme" --width 400 --height 300)

if [ -z "$SELECTED_THEME" ]; then
    exit 0
fi

# Apply the theme
notify-send "Theme Switcher" "Applying theme: $SELECTED_THEME..." -t 2000

# 1. Update the 'active' symlink
rm -f "$THEME_DIR/active"
ln -s "$THEME_DIR/$SELECTED_THEME" "$THEME_DIR/active"

# 2. Reload Kitty without restarting (if running)
if pgrep -x kitty > /dev/null; then
    # Kitty requires remote control enabled.
    kitty @ set-colors -a "$THEME_DIR/active/kitty.conf" || true
fi

# 3. Reload Waybar
if pgrep -x waybar > /dev/null; then
    killall -SIGUSR2 waybar
fi

# 4. Reload SwayNC
if pgrep -x swaync > /dev/null; then
    swaync-client -rs
fi

# 5. Update Neovim theme (modifies chadrc.lua)
if [ -f "$THEME_DIR/active/nvim_theme.txt" ]; then
    NVIM_THEME=$(cat "$THEME_DIR/active/nvim_theme.txt")
    sed -i "s/theme = \".*\"/theme = \"$NVIM_THEME\"/" "$HOME/.config/nvim/lua/chadrc.lua"
fi

# 6. Change Wallpaper
# Set default image if wallpaper exists
if [ -f "$THEME_DIR/active/wallpaper.jpg" ]; then
    swww img "$THEME_DIR/active/wallpaper.jpg" --transition-type outer --transition-pos 0.5,0.5 --transition-fps 60 --transition-duration 1.5
elif [ -f "$THEME_DIR/active/wallpaper.png" ]; then
    swww img "$THEME_DIR/active/wallpaper.png" --transition-type outer --transition-pos 0.5,0.5 --transition-fps 60 --transition-duration 1.5
fi

notify-send "Theme Switcher" "Theme $SELECTED_THEME applied successfully!"
