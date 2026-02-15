#!/bin/bash

# Hyprsunset toggle script for blue light filter
STATE_FILE="$HOME/.config/waybar/.hyprsunset_state"
TEMP_FILE="$HOME/.config/waybar/.hyprsunset_temp"

# Initialize state file if it doesn't exist
if [ ! -f "$STATE_FILE" ]; then
    echo "off" > "$STATE_FILE"
fi

# Initialize temperature file with default if it doesn't exist
if [ ! -f "$TEMP_FILE" ]; then
    echo "4500" > "$TEMP_FILE"
fi

# Function to get current temperature
get_temp() {
    cat "$TEMP_FILE"
}

# Function to set temperature
set_temp() {
    echo "$1" > "$TEMP_FILE"
}

# Function to get current state
get_state() {
    cat "$STATE_FILE"
}

# Function to check if hyprsunset is running
is_running() {
    pgrep -x hyprsunset > /dev/null
}

# Function to start hyprsunset
start_hyprsunset() {
    local temp=$(get_temp)
    hyprsunset -t "$temp" &
    echo "on" > "$STATE_FILE"
}

# Function to stop hyprsunset
stop_hyprsunset() {
    pkill hyprsunset
    echo "off" > "$STATE_FILE"
}

case "$1" in
    get)
        # Output for waybar (JSON format)
        if is_running; then
            temp=$(get_temp)
            echo "{\"text\":\"󰖔\",\"tooltip\":\"Night Light: ON (${temp}K)\",\"class\":\"active\"}"
        else
            echo '{"text":"󰖕","tooltip":"Night Light: OFF","class":"inactive"}'
        fi
        ;;
    toggle)
        # Toggle hyprsunset
        if is_running; then
            stop_hyprsunset
        else
            start_hyprsunset
        fi
        ;;
    menu)
        # Show temperature selection menu
        selected=$(echo -e "2500K - Very Warm (Candlelight)\n3000K - Warm (Sunset)\n3500K - Warm Orange\n4000K - Soft Warm\n4500K - Balanced (Default)\n5000K - Slightly Cool\n5500K - Cooler\n6500K - Daylight" | wofi --dmenu --prompt "Night Light Temperature" --insensitive)
        
        if [ -n "$selected" ]; then
            temp=$(echo "$selected" | grep -oP '^\d+')
            set_temp "$temp"
            
            # Always turn on with the new temperature
            if is_running; then
                stop_hyprsunset
                sleep 0.2
            fi
            start_hyprsunset
            
            notify-send "Night Light" "Temperature set to ${temp}K"
        fi
        ;;
    *)
        echo "Usage: $0 {get|toggle|menu}"
        exit 1
        ;;
esac
