#!/bin/bash

# Get volume percentage
VOLUME=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2 * 100)}')

# Check if muted
MUTED=$(wpctl get-volume @DEFAULT_AUDIO_SINK@ | grep -q "MUTED" && echo "true" || echo "false")

# Get default sink name
DEFAULT_SINK=$(pactl get-default-sink)

# Get device description/name using pactl
DEVICE_NAME=$(pactl list sinks | grep -A 30 "Name: $DEFAULT_SINK" | grep "Description:" | cut -d':' -f2- | xargs)

# Fallback if no description found
if [ -z "$DEVICE_NAME" ]; then
    DEVICE_NAME=$(pactl list sinks | grep -A 30 "Name: $DEFAULT_SINK" | grep "device.description" | cut -d'"' -f2)
fi

# Check if it's a bluetooth device
IS_BLUETOOTH=$(echo "$DEFAULT_SINK" | grep -qi "bluez\|bluetooth" && echo "true" || echo "false")

# Determine icon, text, and tooltip
if [ "$MUTED" = "true" ]; then
    ICON="󰖁"
    TEXT="MUTED"
    CLASS="muted"
    TOOLTIP="Volume: Muted\nDevice: $DEVICE_NAME"
elif [ "$IS_BLUETOOTH" = "true" ]; then
    ICON="󰂰"  # Bluetooth headphone icon
    TEXT="${VOLUME}%"
    CLASS="bluetooth"
    TOOLTIP="Volume: ${VOLUME}%\nBluetooth: $DEVICE_NAME"
else
    # Regular speaker icons based on volume level
    if [ "$VOLUME" -ge 70 ]; then
        ICON="󰕾"  # High volume
    elif [ "$VOLUME" -ge 30 ]; then
        ICON="󰖀"  # Medium volume
    else
        ICON="󰕿"  # Low volume
    fi
    TEXT="${VOLUME}%"
    CLASS="normal"
    TOOLTIP="Volume: ${VOLUME}%\nSpeaker: $DEVICE_NAME"
fi

# Output JSON for waybar
echo "{\"text\":\"$ICON $TEXT\",\"tooltip\":\"$TOOLTIP\",\"class\":\"$CLASS\"}"
