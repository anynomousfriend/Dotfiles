#!/bin/bash

# Get the default network interface
interface=$(ip route | grep '^default' | awk '{print $5}' | head -n 1)

# Check if it's wifi or ethernet
if [[ $interface == wl* ]]; then
    # WiFi interface - use nmcli instead of iwgetid
    ssid=$(nmcli -t -f active,ssid dev wifi | grep '^yes' | cut -d':' -f2)
    if [ -z "$ssid" ]; then
        # WiFi exists but not connected
        echo '{"text":"󰖪","tooltip":"WiFi Disconnected","class":"disconnected"}'
    else
        # WiFi connected - show icon and SSID in tooltip
        echo "{\"text\":\"󰖩\",\"tooltip\":\"$ssid\",\"class\":\"connected\"}"
    fi
elif [[ $interface == en* ]] || [[ $interface == eth* ]]; then
    # Ethernet interface
    echo '{"text":"󰈀","tooltip":"Ethernet Connected","class":"ethernet"}'
else
    # No network interface
    echo '{"text":"󰌙","tooltip":"Network Down","class":"down"}'
fi
