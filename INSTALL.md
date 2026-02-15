# Hyprland Desktop Environment Installation Guide

This guide covers the installation of a complete Hyprland desktop environment on Fedora with all required packages and dependencies.

## Quick Start

```bash
chmod +x install.sh
./install.sh
```

## What Gets Installed

### Core Hyprland Packages
- **hyprland** - Dynamic tiling Wayland compositor
- **hyprlock** - Screen locker for Hyprland
- **hypridle** - Idle management daemon
- **hyprpaper** - Wallpaper utility
- **hyprcursor** - Cursor theme manager
- **hyprpicker** - Color picker tool
- **xdg-desktop-portal-hyprland** - Screen sharing support

### Wayland Tools
- **waybar** - Customizable status bar
- **wofi** - Application launcher (dmenu replacement)
- **swaync** - Notification daemon (SwayNotificationCenter)
- **swayosd** - On-screen display for volume/brightness
- **swww** - Wallpaper daemon with smooth transitions
- **grim** - Screenshot tool for Wayland
- **slurp** - Region selector for screenshots
- **satty** - Screenshot annotation and editing tool
- **wl-clipboard** - Clipboard utilities (wl-copy, wl-paste)
- **cliphist** - Clipboard history manager
- **wlsunset** - Blue light filter

### Terminal & Shell
- **kitty** - GPU-accelerated terminal emulator
- **zellij** - Terminal multiplexer (tmux alternative)
- **zsh** - Z Shell

### Audio & Multimedia
- **pipewire** - Modern audio server
- **pipewire-pulseaudio** - PulseAudio compatibility layer
- **wireplumber** - PipeWire session manager
- **pavucontrol** - Volume control GUI
- **playerctl** - Media player control (play/pause/next/prev)

### Power & Brightness
- **brightnessctl** - Screen brightness control
- **tlp** - Advanced power management
- **tlp-rdw** - TLP Radio Device Wizard

### Network & Bluetooth
- **NetworkManager** - Network connection manager
- **network-manager-applet** - NetworkManager GUI (nm-applet)
- **bluez** - Bluetooth protocol stack
- **bluez-tools** - Bluetooth command-line tools
- **blueman** - Bluetooth manager GUI

### Desktop Applications
- **nautilus** - GNOME Files (file manager)
- **polkit-gnome** - Authentication agent for privilege escalation
- **qt5-qtwayland** - Qt5 Wayland support
- **qt6-qtwayland** - Qt6 Wayland support

### Fonts
- **google-noto-fonts** - Google Noto font family
- **google-noto-emoji-fonts** - Emoji support
- **fontawesome-fonts** - Icon fonts
- **JetBrainsMono Nerd Font** - Included in `fonts/` directory
- **FiraMono Nerd Font** - Included in `fonts/` directory

### Utilities
- **jq** - JSON processor (used in scripts)
- **inotify-tools** - File system event monitoring
- **xdg-utils** - Desktop integration utilities
- **xdg-user-dirs** - User directory management
- **polkit** - Authorization framework

## COPR Repositories

The script enables the following COPR repositories:

- **solopasha/hyprland** - Hyprland and ecosystem packages

## Post-Installation Steps

### 1. Copy Configuration Files

```bash
# Copy all configuration files
cp -r hypr/.config/hypr ~/.config/
cp -r waybar/.config/waybar ~/.config/
cp -r kitty/.config/kitty ~/.config/
cp -r wofi/.config/wofi ~/.config/
cp -r swaync/.config/swaync ~/.config/
cp -r zellij/.config/zellij ~/.config/
```

### 2. Install Nerd Fonts

```bash
# Copy fonts to user directory
cp -r fonts/.local/share/fonts/* ~/.local/share/fonts/

# Rebuild font cache
fc-cache -fv
```

### 3. Set Up Directories

The script automatically creates:
- `~/Pictures/Screenshots` - Screenshot storage
- `~/Pictures/Wallpaper` - Wallpaper storage

Add some wallpapers to `~/Pictures/Wallpaper/` for the wallpaper picker to work.

### 4. Configure Display Manager

If using **GDM** (GNOME Display Manager):
```bash
sudo nano /etc/gdm/custom.conf
```
Make sure `WaylandEnable=false` is commented out:
```ini
#WaylandEnable=false
```

If using **SDDM**:
```bash
sudo dnf install sddm
sudo systemctl enable sddm
sudo systemctl set-default graphical.target
```

### 5. Log Out and Select Hyprland

- Log out of your current session
- At the login screen, select "Hyprland" from the session menu
- Log in

## Configuration Overview

### Key Bindings (Super = Windows Key)

| Keybind | Action |
|---------|--------|
| `Super + Return` | Open terminal (Kitty) |
| `Super + Space` | Application launcher (Wofi) |
| `Super + Q` | Close active window |
| `Super + Shift + Q` | Power menu |
| `Super + E` | File manager (Nautilus) |
| `Super + K` | Show keybindings cheatsheet |
| `Super + Ctrl + L` | Lock screen |
| `Super + Ctrl + W` | Wallpaper picker |
| `Super + Shift + W` | Random wallpaper |
| `Super + Ctrl + M` | Monitor setup |
| `Print` | Screenshot area |
| `Shift + Print` | Screenshot fullscreen |
| `Alt + Print` | Screenshot window |
| `Super + 1-9` | Switch to workspace 1-9 |
| `Super + Shift + 1-9` | Move window to workspace 1-9 |

### Features

- **Black & White Theme** - Consistent monochrome aesthetic across all applications
- **Auto-reload** - Configuration changes are automatically detected and applied
- **Multi-monitor Support** - Dynamic monitor configuration with saved profiles
- **Lid Handler** - Intelligent workspace management when closing laptop lid
- **Power Management** - TLP integration with AC/Battery mode switching
- **Blue Light Filter** - Night light with adjustable temperature (hyprsunset/wlsunset)
- **Caffeine Mode** - Prevent screen lock and sleep
- **OSD Notifications** - Volume and brightness on-screen display
- **Screenshot Tools** - Area, fullscreen, and window capture with annotation
- **Wallpaper Management** - Random wallpaper selection with smooth transitions

## Troubleshooting

### hyprsunset Not Available

If `hyprsunset` is not available in repositories, the script will offer to build it from source. Alternatively, you can use `wlsunset`:

```bash
# Replace hyprsunset with wlsunset in the script
wlsunset -T 4500 &
```

### PipeWire Audio Issues

If audio is not working:
```bash
systemctl --user enable --now pipewire pipewire-pulse wireplumber
```

### Waybar Not Starting

Check the waybar configuration:
```bash
waybar -c ~/.config/waybar/config -s ~/.config/waybar/style.css
```

### Screen Sharing Not Working

Make sure xdg-desktop-portal-hyprland is running:
```bash
systemctl --user enable --now xdg-desktop-portal-hyprland
```

## Optional Packages

The script prompts for optional packages like Firefox. You can install additional software manually:

```bash
# Development
sudo dnf install code neovim git

# Browsers
sudo dnf install firefox chromium

# Media
sudo dnf install vlc mpv

# Graphics
sudo dnf install gimp inkscape

# Office
sudo dnf install libreoffice
```

## Customization

All configuration files use a **Black & White** theme with:
- Sharp corners (no rounding)
- Monochrome color scheme
- JetBrainsMono Nerd Font
- Minimalist design

Modify the configuration files in `~/.config/` to customize:
- Colors: Edit CSS/config files
- Keybindings: Edit `hypr/hyprland.conf`
- Waybar modules: Edit `waybar/config`
- Terminal theme: Edit `kitty/kitty.conf`

## Updating

To update Hyprland and related packages:

```bash
sudo dnf upgrade --refresh
```

## Uninstalling

To remove Hyprland and related packages:

```bash
sudo dnf remove hyprland hyprlock hypridle waybar wofi swaync swayosd
sudo dnf copr remove solopasha/hyprland
```

## Resources

- [Hyprland Wiki](https://wiki.hyprland.org/)
- [Waybar Documentation](https://github.com/Alexays/Waybar/wiki)
- [Wofi Documentation](https://hg.sr.ht/~scoopta/wofi)
- [Kitty Documentation](https://sw.kovidgoyal.net/kitty/)

## Support

For issues specific to this configuration:
1. Check configuration files in `.config/` directories
2. Review script files in `hypr/.config/hypr/scripts/`
3. Check logs: `journalctl --user -xe`

For Hyprland issues:
- [Hyprland GitHub Issues](https://github.com/hyprwm/Hyprland/issues)
- [Hyprland Discord](https://discord.gg/hQ9XvMUjjr)
