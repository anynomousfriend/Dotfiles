#!/bin/bash

# Caffeine script - manages idle timeout settings
STATE_FILE="$HOME/.config/hypr/.caffeine_state"

# Initialize state file if it doesn't exist
if [ ! -f "$STATE_FILE" ]; then
    echo "600" > "$STATE_FILE"  # Default: 10 minutes (600 seconds)
fi

# Function to get current state
get_state() {
    cat "$STATE_FILE"
}

# Function to set state
set_state() {
    echo "$1" > "$STATE_FILE"
    restart_hypridle
}

# Function to restart hypridle with new timeout
restart_hypridle() {
    pkill hypridle
    sleep 0.5
    ~/.config/hypr/scripts/start-hypridle.sh &
}

# Function to get icon based on state
get_icon() {
    local timeout=$(get_state)
    case $timeout in
        0)
            echo "󰅶"  # Coffee cup - Never sleep (yellow)
            ;;
        600)
            echo "󰅶"  # Coffee cup - 10 minutes (green)
            ;;
        1200)
            echo "󰅶"  # Coffee cup - 20 minutes (orange)
            ;;
        1800)
            echo "󰅶"  # Coffee cup - 30 minutes (red)
            ;;
        *)
            echo "󰅶"  # Coffee cup - unknown
            ;;
    esac
}

# Function to get text based on state
get_text() {
    local timeout=$(get_state)
    case $timeout in
        0)
            echo "Never"
            ;;
        600)
            echo "10m"
            ;;
        1200)
            echo "20m"
            ;;
        1800)
            echo "30m"
            ;;
        *)
            echo "${timeout}s"
            ;;
    esac
}

# Main command handling
case "$1" in
    get)
        # Output for waybar (JSON format)
        icon=$(get_icon)
        text=$(get_text)
        timeout=$(get_state)
        
        case $timeout in
            0)
                class="never"
                ;;
            600)
                class="min10"
                ;;
            1200)
                class="min20"
                ;;
            1800)
                class="min30"
                ;;
            *)
                class="inactive"
                ;;
        esac
        
        echo "{\"text\":\"$icon\",\"tooltip\":\"Sleep timeout: $text\",\"class\":\"$class\"}"
        ;;
    menu)
        # Show wofi menu to select timeout
        selected=$(echo -e "Never\n10 minutes\n20 minutes\n30 minutes" | wofi --dmenu --prompt "Sleep Timeout" --insensitive)
        
        case "$selected" in
            "Never")
                set_state 0
                ;;
            "10 minutes")
                set_state 600
                ;;
            "20 minutes")
                set_state 1200
                ;;
            "30 minutes")
                set_state 1800
                ;;
        esac
        ;;
    set)
        # Set specific timeout (in seconds)
        if [ -n "$2" ]; then
            set_state "$2"
        fi
        ;;
    *)
        echo "Usage: $0 {get|menu|set <seconds>}"
        exit 1
        ;;
esac
