#!/bin/bash

# Bluetooth TUI Manager
# Uses wofi as a menu system for bluetooth operations

# Check if bluetoothctl is available
if ! command -v bluetoothctl &> /dev/null; then
    notify-send "Bluetooth Error" "bluetoothctl not found"
    exit 1
fi

# Function to get bluetooth status
get_bt_status() {
    bluetoothctl show | grep "Powered" | awk '{print $2}'
}

# Function to get paired devices
get_paired_devices() {
    bluetoothctl devices Paired | cut -d' ' -f2-
}

# Function to get connected devices
get_connected_devices() {
    bluetoothctl devices Connected | cut -d' ' -f2-
}

# Function to check if device is connected
is_device_connected() {
    local mac="$1"
    bluetoothctl info "$mac" | grep -q "Connected: yes"
}

# Main menu
show_main_menu() {
    local bt_status=$(get_bt_status)
    local menu_items=""
    
    if [ "$bt_status" = "yes" ]; then
        menu_items="Turn Bluetooth OFF\nScan for Devices\nPaired Devices\nDisconnect All"
    else
        menu_items="Turn Bluetooth ON"
    fi
    
    echo -e "$menu_items" | wofi --dmenu --prompt "Bluetooth" --width 300 --height 200
}

# Scan and pair menu
show_scan_menu() {
    # Start scanning in background immediately
    bluetoothctl --timeout 6 scan on &
    local scan_pid=$!
    
    # Show scanning notification
    notify-send "Bluetooth" "Scanning for devices..." &
    
    # Wait briefly for initial scan results
    sleep 3
    
    # Get available devices (scan continues in background)
    local devices=$(bluetoothctl devices | cut -d' ' -f2-)
    
    if [ -z "$devices" ]; then
        # Wait a bit more if no devices found initially
        sleep 2
        devices=$(bluetoothctl devices | cut -d' ' -f2-)
    fi
    
    # Stop scanning before showing menu
    kill $scan_pid 2>/dev/null
    bluetoothctl scan off
    
    if [ -z "$devices" ]; then
        notify-send "Bluetooth" "No devices found"
        return
    fi
    
    # Show devices in menu
    local selected=$(echo "$devices" | wofi --dmenu --prompt "Select Device to Pair" --width 400 --height 300)
    
    if [ -n "$selected" ]; then
        local mac=$(echo "$selected" | awk '{print $1}')
        local name=$(echo "$selected" | cut -d' ' -f2-)
        
        notify-send "Bluetooth" "Pairing with $name..."
        bluetoothctl pair "$mac"
        bluetoothctl trust "$mac"
        bluetoothctl connect "$mac"
        
        if [ $? -eq 0 ]; then
            notify-send "Bluetooth" "Successfully connected to $name"
        else
            notify-send "Bluetooth" "Failed to connect to $name"
        fi
    fi
}

# Paired devices menu
show_paired_menu() {
    local devices=$(get_paired_devices)
    
    if [ -z "$devices" ]; then
        notify-send "Bluetooth" "No paired devices"
        return
    fi
    
    # Add connection status to device names
    local device_list=""
    while IFS= read -r device; do
        local mac=$(echo "$device" | awk '{print $1}')
        local name=$(echo "$device" | cut -d' ' -f2-)
        
        if is_device_connected "$mac"; then
            device_list="${device_list}󰂱 $name (Connected)\n"
        else
            device_list="${device_list}󰂲 $name\n"
        fi
    done <<< "$devices"
    
    local selected=$(echo -e "$device_list" | wofi --dmenu --prompt "Paired Devices" --width 400 --height 300)
    
    if [ -n "$selected" ]; then
        # Remove icon and status
        local name=$(echo "$selected" | sed 's/^[^ ]* //' | sed 's/ (Connected)//')
        
        # Find MAC address
        local mac=$(get_paired_devices | grep "$name" | awk '{print $1}')
        
        # Show device actions
        local action=$(echo -e "Connect\nDisconnect\nRemove (Unpair)" | wofi --dmenu --prompt "$name" --width 300 --height 150)
        
        case "$action" in
            "Connect")
                bluetoothctl connect "$mac"
                notify-send "Bluetooth" "Connecting to $name..."
                ;;
            "Disconnect")
                bluetoothctl disconnect "$mac"
                notify-send "Bluetooth" "Disconnected from $name"
                ;;
            "Remove (Unpair)")
                bluetoothctl remove "$mac"
                notify-send "Bluetooth" "Removed $name"
                ;;
        esac
    fi
}

# Main script logic
case "$1" in
    menu)
        # Show main menu and handle selection
        selection=$(show_main_menu)
        
        case "$selection" in
            "Turn Bluetooth ON")
                bluetoothctl power on
                notify-send "Bluetooth" "Bluetooth turned ON"
                ;;
            "Turn Bluetooth OFF")
                bluetoothctl power off
                notify-send "Bluetooth" "Bluetooth turned OFF"
                ;;
            "Scan for Devices")
                show_scan_menu
                ;;
            "Paired Devices")
                show_paired_menu
                ;;
            "Disconnect All")
                get_connected_devices | while read device; do
                    mac=$(echo "$device" | awk '{print $1}')
                    bluetoothctl disconnect "$mac"
                done
                notify-send "Bluetooth" "Disconnected all devices"
                ;;
        esac
        ;;
    *)
        echo "Usage: $0 menu"
        exit 1
        ;;
esac
