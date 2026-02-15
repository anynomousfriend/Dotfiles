#!/bin/bash

# TLP Power Mode Switcher
# Manages AC/Battery modes for TLP

# Function to get current power mode
get_mode() {
    # Check if on AC or battery
    if [ -f /sys/class/power_supply/AC/online ]; then
        ac_status=$(cat /sys/class/power_supply/AC/online)
    elif [ -f /sys/class/power_supply/AC0/online ]; then
        ac_status=$(cat /sys/class/power_supply/AC0/online)
    else
        # Fallback - check battery status
        ac_status=$(cat /sys/class/power_supply/BAT*/status | grep -q "Discharging" && echo "0" || echo "1")
    fi
    
    if [ "$ac_status" = "1" ]; then
        echo "performance"
    else
        echo "battery"
    fi
}

# Function to get icon and text
get_display() {
    mode=$(get_mode)
    
    case "$mode" in
        performance)
            echo '{"text":"󰓅","tooltip":"Power Mode: Performance (AC)","class":"performance"}'
            ;;
        battery)
            echo '{"text":"󰾅","tooltip":"Power Mode: Battery Saver","class":"battery"}'
            ;;
    esac
}

# Function to show mode menu
show_menu() {
    selected=$(echo -e "AC Mode (Performance)\nBattery Mode (Power Saving)\nAuto (Detect AC/Battery)" | wofi --dmenu --prompt "TLP Power Mode" --insensitive)
    
    case "$selected" in
        "AC Mode (Performance)")
            sudo tlp ac
            notify-send "TLP" "Switched to AC Mode (Performance)"
            ;;
        "Battery Mode (Power Saving)")
            sudo tlp bat
            notify-send "TLP" "Switched to Battery Mode (Power Saving)"
            ;;
        "Auto (Detect AC/Battery)")
            sudo tlp start
            notify-send "TLP" "Auto mode - following AC/Battery status"
            ;;
    esac
}

case "$1" in
    get)
        get_display
        ;;
    menu)
        show_menu
        ;;
    *)
        echo "Usage: $0 {get|menu}"
        exit 1
        ;;
esac
