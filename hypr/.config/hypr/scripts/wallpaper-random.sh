#!/bin/bash

# Random Wallpaper Switcher
WALLPAPER_DIR="$HOME/Pictures/Wallpaper"
CURRENT_WALLPAPER_FILE="$HOME/.config/hypr/.current_wallpaper"

# Check if directory exists
if [ ! -d "$WALLPAPER_DIR" ]; then
    notify-send "Wallpaper" "Wallpaper directory not found: $WALLPAPER_DIR"
    exit 1
fi

# Find all image files
wallpapers=$(find "$WALLPAPER_DIR" -type f \( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" \) | sort)

if [ -z "$wallpapers" ]; then
    notify-send "Wallpaper" "No wallpapers found in $WALLPAPER_DIR"
    exit 1
fi

case "$1" in
    get)
        # Get current wallpaper name for waybar
        if [ -f "$CURRENT_WALLPAPER_FILE" ]; then
            current=$(cat "$CURRENT_WALLPAPER_FILE")
            echo "{\"text\":\"󰸉\",\"tooltip\":\"Wallpaper: $(basename "$current")\",\"class\":\"active\"}"
        else
            echo '{"text":"󰸉","tooltip":"Random Wallpaper","class":"inactive"}'
        fi
        ;;
    random)
        # Pick a random wallpaper
        random_wallpaper=$(echo "$wallpapers" | shuf -n 1)
        
        # Check if swww-daemon is running
        if ! pgrep -x swww-daemon > /dev/null; then
            swww-daemon &
            sleep 1
        fi
        
        # Apply the wallpaper
        swww img "$random_wallpaper" --transition-type random --transition-fps 60 --transition-duration 2
        
        # Save current wallpaper
        echo "$random_wallpaper" > "$CURRENT_WALLPAPER_FILE"
        
        # Notify
        notify-send "Wallpaper" "Applied: $(basename "$random_wallpaper")"
        ;;
    *)
        echo "Usage: $0 {get|random}"
        exit 1
        ;;
esac
