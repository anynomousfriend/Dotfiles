# Multi-Monitor Setup for Hyprland

This setup provides intelligent multi-monitor management with automatic workspace distribution and lid event handling.

## Features

- **Dual Monitor Mode**: Workspace 1 on laptop, workspaces 2-10 on external monitor
- **Single Monitor Mode**: All workspaces on one screen (when lid is closed)
- **Automatic Lid Detection**: Monitors lid events and automatically reconfigures displays
- **Position Configuration**: Set laptop position relative to external monitor (left/right/up/down)
- **Separate Waybars**: Each monitor gets its own Waybar showing relevant workspaces
- **Window Migration**: Windows automatically move when switching between modes

## Workspace Distribution

### Dual Monitor (Lid Open + External Monitor)
- **Laptop Screen (eDP-1)**: Workspace 1
- **External Monitor**: Workspaces 2-10

### Single Monitor (Lid Closed or No External Monitor)
- **Active Monitor**: All workspaces (1-10)

## Setup Instructions

### 1. Install the systemd service (optional but recommended)

```bash
~/.config/hypr/scripts/install-monitor-service.sh
systemctl --user enable hypr-monitor-handler.service
systemctl --user start hypr-monitor-handler.service
```

This enables automatic lid event monitoring in the background.

### 2. Reload Hyprland configuration

```bash
hyprctl reload
```

Or press `Super + Shift + R`

## Usage

### Manual Monitor Configuration

Press `Super + Ctrl + M` to manually configure monitors. This will:
1. Detect connected monitors
2. Ask for laptop position (left/right/above/below external monitor)
3. Ask which monitor should be primary
4. Apply the configuration and restart Waybar

### Automatic Behavior

Once configured, the system automatically handles:

- **External Monitor Connected**: Prompts for configuration (first time only, then remembers)
- **Lid Closed**: Disables laptop screen, moves all workspaces to external monitor
- **Lid Opened**: Restores dual monitor setup with saved configuration

## Scripts

### monitor-setup.sh
Main configuration script for setting up monitors. Can be run:
- Interactively: Prompts for position and primary monitor
- Automatically: Uses saved configuration with `--auto` flag

Usage:
```bash
~/.config/hypr/scripts/monitor-setup.sh          # Interactive
~/.config/hypr/scripts/monitor-setup.sh --auto   # Use saved config
```

### lid-handler.sh
Handles lid events and monitor changes. Can be used:
- `monitor`: Run as background service (monitors lid events)
- `close`: Handle lid close event manually
- `open`: Handle lid open event manually

Usage:
```bash
~/.config/hypr/scripts/lid-handler.sh monitor    # Background monitoring
~/.config/hypr/scripts/lid-handler.sh close      # Manual lid close
~/.config/hypr/scripts/lid-handler.sh open       # Manual lid open
```

### waybar.sh
Launches Waybar with appropriate configuration for monitor mode.

Usage:
```bash
~/.config/hypr/scripts/waybar.sh single    # Single monitor mode
~/.config/hypr/scripts/waybar.sh dual      # Dual monitor mode
~/.config/hypr/scripts/waybar.sh           # Auto-detect
```

## Configuration Files

- **~/.config/hypr/.monitor_config**: Stores saved monitor configuration
  - `EXTERNAL_MONITOR`: Name of external monitor
  - `POSITION`: Laptop position relative to external (left/right/above/below)
  - `PRIMARY`: Primary monitor (external/laptop)
  - `MODE`: Current mode (single/dual)
  - `LID_STATE`: Lid state (open/closed)

## Waybar Configurations

- **config-single**: Full Waybar for single monitor mode (all workspaces)
- **config-dual-laptop**: Minimal Waybar for laptop screen (workspace 1, clock, battery)
- **config-dual-external**: Full Waybar for external monitor (workspaces 2-10, all modules)

## Keybindings

- `Super + Ctrl + M`: Open monitor configuration dialog

## Troubleshooting

### Monitors not detected
```bash
hyprctl monitors    # List all monitors
```

### Check lid event monitoring
```bash
systemctl --user status hypr-monitor-handler.service
journalctl --user -u hypr-monitor-handler.service -f
```

### Reset monitor configuration
```bash
rm ~/.config/hypr/.monitor_config
~/.config/hypr/scripts/monitor-setup.sh
```

### Waybar not showing on correct monitor
```bash
killall waybar
~/.config/hypr/scripts/waybar.sh dual    # or single
```

### Manual workspace assignment
If workspaces get misaligned:
```bash
# Move workspace 1 to laptop
hyprctl dispatch moveworkspacetomonitor "1 eDP-1"

# Move workspace 2 to external (replace HDMI-A-1 with your external monitor)
hyprctl dispatch moveworkspacetomonitor "2 HDMI-A-1"
```

## Dependencies

- hyprland
- hyprctl
- jq
- waybar
- dbus-monitor (for lid events)
- acpi_listen (alternative lid detection)
- systemd (for user services)

## Notes

- The laptop monitor is always named `eDP-1`
- External monitor names vary (HDMI-A-1, DP-1, etc.)
- Configuration is saved and restored automatically
- Lid events are monitored via systemd logind and ACPI
