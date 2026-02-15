#!/bin/bash

# Install systemd user service for monitor/lid event handling

SERVICE_DIR="$HOME/.config/systemd/user"
SERVICE_FILE="$SERVICE_DIR/hypr-monitor-handler.service"

# Create directory if it doesn't exist
mkdir -p "$SERVICE_DIR"

# Create the service file
cat > "$SERVICE_FILE" << 'EOF'
[Unit]
Description=Hyprland Monitor and Lid Event Handler
After=graphical-session.target
PartOf=graphical-session.target

[Service]
Type=simple
ExecStart=%h/.config/hypr/scripts/lid-handler.sh monitor
Restart=on-failure
RestartSec=5

[Install]
WantedBy=hyprland-session.target
EOF

# Reload systemd user daemon
systemctl --user daemon-reload

echo "Service installed at: $SERVICE_FILE"
echo ""
echo "To enable and start the service, run:"
echo "  systemctl --user enable hypr-monitor-handler.service"
echo "  systemctl --user start hypr-monitor-handler.service"
echo ""
echo "To check status:"
echo "  systemctl --user status hypr-monitor-handler.service"
