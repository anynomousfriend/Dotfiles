#!/bin/bash

# Lid event handler for Hyprland multi-monitor setup
# Listens to systemd-logind lid events and manages monitor configuration

CONFIG_FILE="$HOME/.config/hypr/.monitor_config"
LAPTOP_MONITOR="eDP-1"
LOCK_FILE="/tmp/hypr_lid_handler.lock"

# Prevent multiple instances
if [ -f "$LOCK_FILE" ]; then
    exit 0
fi
touch "$LOCK_FILE"
trap "rm -f $LOCK_FILE" EXIT

# Function to get external monitors
get_external_monitor() {
    hyprctl monitors -j | jq -r '.[] | select(.name != "'"$LAPTOP_MONITOR"'") | .name' | head -n 1
}

# Function to handle lid close
handle_lid_close() {
    echo "Lid closed event detected"
    
    local external_monitor=$(get_external_monitor)
    
    if [ -n "$external_monitor" ]; then
        # External monitor present - disable laptop screen and move all workspaces
        echo "External monitor found: $external_monitor"
        
        # Move all windows from workspace 1 (and any others on laptop) to external monitor
        # First, move workspace 1 to external monitor
        hyprctl dispatch moveworkspacetomonitor "1 $external_monitor" 2>/dev/null
        
        # Reassign all workspaces to external monitor
        for i in {1..10}; do
            hyprctl keyword workspace "$i,monitor:$external_monitor,default:false"
        done
        
        # Disable laptop monitor
        hyprctl keyword monitor "$LAPTOP_MONITOR,disable"
        
        # Update config
        echo "ACTIVE_MONITOR=$external_monitor" > "$CONFIG_FILE"
        echo "MODE=single" >> "$CONFIG_FILE"
        echo "LID_STATE=closed" >> "$CONFIG_FILE"
        
        # Restart Waybar for single monitor
        ~/.config/hypr/scripts/waybar.sh single
        
        notify-send "Lid Closed" "All workspaces moved to $external_monitor"
    else
        # No external monitor - system will likely suspend (default behavior)
        echo "No external monitor found - allowing default suspend behavior"
    fi
}

# Function to handle lid open
handle_lid_open() {
    echo "Lid opened event detected"
    
    # Small delay to let monitors stabilize
    sleep 1
    
    local external_monitor=$(get_external_monitor)
    
    if [ -n "$external_monitor" ]; then
        # External monitor present - restore dual monitor setup
        echo "External monitor found: $external_monitor"
        
        # Re-enable laptop monitor
        hyprctl keyword monitor "$LAPTOP_MONITOR,preferred,auto,1.33"
        
        # Run monitor setup with saved config if available
        if [ -f "$CONFIG_FILE" ]; then
            source "$CONFIG_FILE"
            if [ -n "$EXTERNAL_MONITOR" ] && [ -n "$POSITION" ] && [ -n "$PRIMARY" ]; then
                # Use saved configuration
                ~/.config/hypr/scripts/monitor-setup.sh --auto
                notify-send "Lid Opened" "Dual monitor mode restored"
                return
            fi
        fi
        
        # No saved config - prompt user
        ~/.config/hypr/scripts/monitor-setup.sh
    else
        # Just laptop - configure for single monitor
        hyprctl keyword monitor "$LAPTOP_MONITOR,preferred,auto,1.33"
        
        for i in {1..10}; do
            hyprctl keyword workspace "$i,monitor:$LAPTOP_MONITOR,default:false"
        done
        
        echo "ACTIVE_MONITOR=$LAPTOP_MONITOR" > "$CONFIG_FILE"
        echo "MODE=single" >> "$CONFIG_FILE"
        echo "LID_STATE=open" >> "$CONFIG_FILE"
        
        ~/.config/hypr/scripts/waybar.sh single
        
        notify-send "Lid Opened" "Laptop monitor only"
    fi
}

# Monitor lid state changes using logind
monitor_lid_events() {
    echo "Starting lid event monitor..."
    
    # Monitor logind for lid switch events
    dbus-monitor --system "type='signal',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'" 2>/dev/null | \
    while read -r line; do
        if echo "$line" | grep -q "boolean true"; then
            # System is preparing to sleep (lid closing)
            handle_lid_close
        elif echo "$line" | grep -q "boolean false"; then
            # System is waking (lid opening)
            handle_lid_open
        fi
    done &
    
    # Also monitor for lid switch specifically
    acpi_listen 2>/dev/null | while read -r event; do
        case "$event" in
            *"button/lid LID close"*)
                handle_lid_close
                ;;
            *"button/lid LID open"*)
                handle_lid_open
                ;;
        esac
    done
}

# Main
case "$1" in
    close)
        handle_lid_close
        ;;
    open)
        handle_lid_open
        ;;
    monitor)
        monitor_lid_events
        ;;
    *)
        echo "Usage: $0 {close|open|monitor}"
        echo "  close   - Handle lid close event"
        echo "  open    - Handle lid open event"
        echo "  monitor - Start monitoring lid events (run as background service)"
        exit 1
        ;;
esac
