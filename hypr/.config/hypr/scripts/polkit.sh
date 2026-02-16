#!/bin/bash

# Polkit Authentication Agent Launcher with fallback
# Tries multiple polkit agents in order of preference

# List of polkit agents to try (in order of preference)
AGENTS=(
    "/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1"
    "/usr/libexec/polkit-gnome-authentication-agent-1"
    "/usr/libexec/mate-polkit"
    "/usr/bin/mate-polkit"
    "/usr/libexec/polkit-mate-authentication-agent-1"
    "/usr/libexec/lxqt-policykit-agent"
    "/usr/lib/x86_64-linux-gnu/libexec/polkit-kde-authentication-agent-1"
    "/usr/bin/lxpolkit"
)

# Try each agent until one is found
for agent in "${AGENTS[@]}"; do
    if [ -f "$agent" ]; then
        echo "Starting polkit agent: $agent"
        exec "$agent" &
        exit 0
    fi
done

# If we get here, no agent was found
notify-send "Polkit" "No authentication agent found!" -u critical
echo "Error: No polkit authentication agent found"
exit 1
