#!/bin/bash

# Start hypridle wrapper that respects caffeine settings
STATE_FILE="$HOME/.config/hypr/.caffeine_state"

# Initialize state file if it doesn't exist
if [ ! -f "$STATE_FILE" ]; then
    echo "600" > "$STATE_FILE"  # Default: 10 minutes
fi

# Read current timeout setting
TIMEOUT=$(cat "$STATE_FILE")

# If timeout is 0 (never sleep), don't start hypridle
if [ "$TIMEOUT" = "0" ]; then
    exit 0
fi

# Create temporary hypridle config with dynamic timeout
TEMP_CONFIG="/tmp/hypridle-$USER.conf"

cat > "$TEMP_CONFIG" << EOF
general {
    lock_cmd = pidof hyprlock || hyprlock
    before_sleep_cmd = loginctl lock-session
    after_sleep_cmd = hyprctl dispatch dpms on
}

# Screen dim after 5 minutes (if timeout > 5 min)
listener {
    timeout = 300
    on-timeout = brightnessctl -s set 10%
    on-resume = brightnessctl -r
}

# Lock screen based on caffeine timeout
listener {
    timeout = $TIMEOUT
    on-timeout = loginctl lock-session
}

# Turn off screen 30 seconds after lock
listener {
    timeout = $((TIMEOUT + 30))
    on-timeout = hyprctl dispatch dpms off
    on-resume = hyprctl dispatch dpms on
}

# Suspend 5 minutes after lock
listener {
    timeout = $((TIMEOUT + 300))
    on-timeout = systemctl suspend
}
EOF

# Start hypridle with the generated config
exec hypridle -c "$TEMP_CONFIG"
