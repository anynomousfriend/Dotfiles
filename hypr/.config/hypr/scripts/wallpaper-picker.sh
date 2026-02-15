#!/bin/bash

# Wallpaper directory
WALLPAPER_DIR="$HOME/Pictures/Wallpaper"

# Check if directory exists
if [ ! -d "$WALLPAPER_DIR" ]; then
    notify-send "Wallpaper Picker" "Wallpaper directory not found: $WALLPAPER_DIR"
    exit 1
fi

# Find all image files (jpg, jpeg, png)
wallpapers=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | sort)

# Check if any wallpapers found
if [ -z "$wallpapers" ]; then
    notify-send "Wallpaper Picker" "No wallpapers found in $WALLPAPER_DIR"
    exit 1
fi

# Show wallpapers in wofi (simple list)
selected=$(echo "$wallpapers" | while read -r path; do 
    basename "$path"
done | wofi --dmenu --prompt "Select Wallpaper" --insensitive)

# Exit if nothing selected
if [ -z "$selected" ]; then
    exit 0
fi

# Get full path of selected wallpaper
selected_path=$(echo "$wallpapers" | grep -F "$selected" | head -n 1)

# Check if swww-daemon is running, if not start it
if ! pgrep -x swww-daemon > /dev/null; then
    swww-daemon &
    sleep 1
fi

# Set the wallpaper with swww (smooth transition)
swww img "$selected_path" --transition-type wipe --transition-fps 60 --transition-duration 1

# Optional: notify user
notify-send "Wallpaper Changed" "Applied: $selected"
