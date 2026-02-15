#!/bin/bash

# Multi-monitor configuration script for Hyprland
# Handles dual monitor setup with workspace assignments

CONFIG_FILE="$HOME/.config/hypr/.monitor_config"
LAPTOP_MONITOR="eDP-1"

# Function to get all connected monitors
get_monitors() {
    hyprctl monitors -j | jq -r '.[].name'
}

# Function to get external monitors (non-laptop)
get_external_monitors() {
    hyprctl monitors -j | jq -r '.[] | select(.name != "'"$LAPTOP_MONITOR"'") | .name'
}

# Function to count active monitors
count_monitors() {
    hyprctl monitors -j | jq '. | length'
}

# Function to prompt for monitor position
prompt_position() {
    echo "Where is your laptop screen relative to the external monitor?"
    echo "1) Left of external monitor"
    echo "2) Right of external monitor"
    echo "3) Above external monitor"
    echo "4) Below external monitor"
    read -p "Enter choice (1-4): " position_choice
    
    case $position_choice in
        1) echo "left" ;;
        2) echo "right" ;;
        3) echo "above" ;;
        4) echo "below" ;;
        *) echo "right" ;; # default
    esac
}

# Function to prompt for primary monitor
prompt_primary() {
    echo ""
    echo "Which monitor should be primary?"
    echo "1) External monitor (recommended)"
    echo "2) Laptop screen"
    read -p "Enter choice (1-2): " primary_choice
    
    case $primary_choice in
        1) echo "external" ;;
        2) echo "laptop" ;;
        *) echo "external" ;; # default
    esac
}

# Function to configure monitors for dual setup
configure_dual_monitors() {
    local external_monitor=$1
    local position=$2
    local primary=$3
    
    # Calculate positions based on laptop position
    local laptop_x=0
    local laptop_y=0
    local external_x=0
    local external_y=0
    
    # Laptop is 1920x1080 scaled by 1.33, external assumed 1920x1080 or higher
    local laptop_width=1920
    local laptop_height=1080
    
    case $position in
        "left")
            laptop_x=0
            external_x=$laptop_width
            ;;
        "right")
            external_x=0
            laptop_x=1920  # Will be adjusted based on external monitor width
            ;;
        "above")
            laptop_y=0
            external_y=$laptop_height
            ;;
        "below")
            external_y=0
            laptop_y=1080  # Will be adjusted based on external monitor height
            ;;
    esac
    
    # Configure monitors
    if [ "$primary" = "external" ]; then
        hyprctl keyword monitor "$external_monitor,preferred,${external_x}x${external_y},1"
        hyprctl keyword monitor "$LAPTOP_MONITOR,preferred,${laptop_x}x${laptop_y},1.33"
    else
        hyprctl keyword monitor "$LAPTOP_MONITOR,preferred,${laptop_x}x${laptop_y},1.33"
        hyprctl keyword monitor "$external_monitor,preferred,${external_x}x${external_y},1"
    fi
    
    # Bind workspaces to monitors
    # Workspace 1 -> Laptop
    hyprctl keyword workspace "1,monitor:$LAPTOP_MONITOR,default:true"
    
    # Workspaces 2-10 -> External monitor
    for i in {2..10}; do
        hyprctl keyword workspace "$i,monitor:$external_monitor,default:true"
    done
    
    # Move any existing workspace 1 to laptop
    hyprctl dispatch moveworkspacetomonitor "1 $LAPTOP_MONITOR" 2>/dev/null
    
    # Move workspaces 2-10 to external
    for i in {2..10}; do
        hyprctl dispatch moveworkspacetomonitor "$i $external_monitor" 2>/dev/null
    done
    
    # Save configuration
    echo "EXTERNAL_MONITOR=$external_monitor" > "$CONFIG_FILE"
    echo "POSITION=$position" >> "$CONFIG_FILE"
    echo "PRIMARY=$primary" >> "$CONFIG_FILE"
    echo "MODE=dual" >> "$CONFIG_FILE"
    
    # Restart Waybar for dual monitor mode
    ~/.config/hypr/scripts/waybar.sh dual
    
    notify-send "Monitor Setup" "Dual monitor mode configured\nLaptop: Workspace 1\nExternal: Workspaces 2-10"
}

# Function to configure single monitor (lid closed or external only)
configure_single_monitor() {
    local monitor=$1
    
    # Set monitor
    hyprctl keyword monitor "$monitor,preferred,auto,1"
    
    # Disable laptop monitor if it's not the active one
    if [ "$monitor" != "$LAPTOP_MONITOR" ]; then
        hyprctl keyword monitor "$LAPTOP_MONITOR,disable"
    fi
    
    # Move all workspaces to the single monitor
    for i in {1..10}; do
        hyprctl keyword workspace "$i,monitor:$monitor,default:false"
        hyprctl dispatch moveworkspacetomonitor "$i $monitor" 2>/dev/null
    done
    
    # Save configuration
    echo "ACTIVE_MONITOR=$monitor" > "$CONFIG_FILE"
    echo "MODE=single" >> "$CONFIG_FILE"
    
    # Restart Waybar for single monitor mode
    ~/.config/hypr/scripts/waybar.sh single
    
    notify-send "Monitor Setup" "Single monitor mode\nAll workspaces on $monitor"
}

# Main logic
main() {
    local num_monitors=$(count_monitors)
    local external_monitor=$(get_external_monitors | head -n 1)
    
    if [ $num_monitors -eq 1 ]; then
        # Single monitor mode
        local active_monitor=$(get_monitors)
        configure_single_monitor "$active_monitor"
    elif [ $num_monitors -ge 2 ] && [ -n "$external_monitor" ]; then
        # Dual monitor mode - prompt for configuration
        if [ "$1" = "--auto" ] && [ -f "$CONFIG_FILE" ]; then
            # Use saved configuration
            source "$CONFIG_FILE"
            if [ "$MODE" = "dual" ]; then
                configure_dual_monitors "$EXTERNAL_MONITOR" "$POSITION" "$PRIMARY"
            fi
        else
            # Interactive configuration
            echo "External monitor detected: $external_monitor"
            position=$(prompt_position)
            primary=$(prompt_primary)
            configure_dual_monitors "$external_monitor" "$position" "$primary"
        fi
    else
        notify-send "Monitor Setup" "No external monitor detected"
    fi
}

# Run main function
main "$@"
