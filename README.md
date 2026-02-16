# ✨ Hyprland Black & White Ink Theme

<div align="center">

![Hyprland](https://img.shields.io/badge/Hyprland-Dynamic%20Tiling-black?style=for-the-badge&logo=wayland&logoColor=white)
![Fedora](https://img.shields.io/badge/Fedora-Linux-294172?style=for-the-badge&logo=fedora&logoColor=white)
![Wayland](https://img.shields.io/badge/Wayland-Protocol-FFB13B?style=for-the-badge&logo=wayland&logoColor=black)

**A minimalist, monochrome Hyprland desktop environment with sharp aesthetics**

[Features](#-features) • [Installation](#-installation) • [Configuration](#-configuration) • [Keybindings](#%EF%B8%8F-keybindings) • [Troubleshooting](#-troubleshooting)

---

</div>

## 📸 Preview

![Hyprland Black & White Theme Screenshot](screenshot-20260215-215559.png)

> *A clean, distraction-free workspace with pure black and white aesthetics - featuring btop system monitor and nitchfetch system info*

- 🎨 **Pure Monochrome** - Consistent black & white theme across all applications
- 🔲 **Sharp Corners** - No rounded borders, crisp geometric design
- ⚡ **Performance** - GPU-accelerated rendering with Hyprland
- 🎯 **Minimalist** - Clean, distraction-free interface
- 🔧 **Highly Customizable** - Every aspect is configurable

---

## 🌟 Features

### 🎨 **Visual Design**
- **Black & White Ink Theme** - Monochrome color scheme throughout
- **Sharp Corners** - No rounding, pure geometric aesthetics
- **JetBrainsMono Nerd Font** - Beautiful monospaced font with icons
- **Smooth Animations** - Carefully tuned bezier curves for fluid motion
- **OSD Notifications** - Clean on-screen display for volume/brightness

### 🖥️ **Window Management**
- **Dynamic Tiling** - Automatic window layout with dwindle algorithm
- **Multi-Monitor Support** - Intelligent workspace distribution across displays
- **Workspace Management** - 10 workspaces with easy navigation
- **Floating Windows** - Toggle between tiling and floating modes

### 🔧 **System Features**
- **Auto-Reload** - Configuration changes detected and applied automatically
- **Power Management** - TLP integration with AC/Battery modes
- **Lid Handler** - Smart workspace management when closing laptop
- **Idle Management** - Screen dimming, locking, and suspend
- **Blue Light Filter** - Adjustable color temperature for night use
- **Caffeine Mode** - Prevent screen lock when needed

### 📱 **Applications & Tools**
- **Waybar** - Customizable status bar with system information
- **Wofi** - Fast, keyboard-driven application launcher
- **SwayNC** - Beautiful notification center
- **Kitty** - GPU-accelerated terminal emulator
- **Zellij** - Modern terminal multiplexer
- **Screenshot Tools** - Area, window, and fullscreen capture with annotation
- **Wallpaper Manager** - Smooth transitions with wallpaper picker

### 🎵 **Multimedia**
- **PipeWire Audio** - Modern audio stack with low latency
- **Bluetooth Support** - Easy device pairing and management
- **Media Controls** - Keyboard shortcuts for play/pause/next/prev
- **Volume OSD** - Visual feedback for audio adjustments

---

## 📦 Installation

### Prerequisites

- **Fedora Linux** (tested on Fedora 39+)
- **Internet connection** for package downloads
- **Basic terminal knowledge**

### Step 1: Clone Repository

```bash
git clone https://github.com/yourusername/hyprland-dotfiles.git
cd hyprland-dotfiles
```

### Step 2: Run Installation Script

The installation script will:
- Update your system
- Enable required COPR repositories
- Install all dependencies
- Set up system services

```bash
chmod +x install.sh
./install.sh
```

This will install:

### Hyprland Ecosystem
- **hyprland** - Wayland compositor
- **hyprlock** - Screen locker
- **hypridle** - Idle daemon
- **hyprpaper** - Wallpaper utility
- **hyprpicker** - Color picker
- **xdg-desktop-portal-hyprland** - Desktop portal for screen sharing

### Wayland Tools
- **waybar** - Status bar
- **wofi** - Application launcher
- **SwayNotificationCenter** - Notification daemon
- **swayosd** - On-screen display (volume/brightness)
- **swww** - Wallpaper daemon (built from source)
- **grim** - Screenshot utility
- **slurp** - Region selector for screenshots
- **satty** - Screenshot annotation tool
- **wl-clipboard** - Clipboard utilities
- **cliphist** - Clipboard manager
- **wlsunset** - Blue light filter

### Terminal Tools
- **kitty** - Terminal emulator
- **zellij** - Terminal multiplexer
- **neovim** - Text editor
- **fzf** - Fuzzy finder

### Audio
- **pipewire** - Audio server
- **pipewire-pulseaudio** - PulseAudio compatibility
- **wireplumber** - Session manager
- **pavucontrol** - Volume control GUI
- **playerctl** - Media player controller

### Power Management
- **brightnessctl** - Brightness control
- **tlp** - Power management
- **tlp-rdw** - TLP Radio Device Wizard

### Network & Bluetooth
- **NetworkManager** - Network manager
- **network-manager-applet** - NM applet
- **bluez** - Bluetooth support
- **bluez-tools** - Bluetooth tools
- **blueman** - Bluetooth manager GUI

### Desktop Applications
- **nautilus** - File manager
- **polkit-gnome** / **mate-polkit** - Authentication agent
- **qt5-qtwayland** - Qt5 Wayland support
- **qt6-qtwayland** - Qt6 Wayland support
- **wlogout** - Logout manager

### Fonts
- **google-noto-fonts** - Noto fonts
- **google-noto-emoji-fonts** - Emoji support
- **fontawesome-fonts** - Font Awesome icons
- **JetBrainsMono Nerd Font** - Included in repository

### Utilities
- **jq** - JSON processor
- **inotify-tools** - File watching
- **xdg-utils** - XDG utilities
- **xdg-user-dirs** - User directories
- **polkit** - Authorization framework
- **libnotify** - Notification library
- **ImageMagick** - Image manipulation
- **curl** / **git** - Networking & version control

### Step 3: Install GNU Stow

GNU Stow is used to manage dotfiles by creating symlinks from this repository to your home directory.

```bash
sudo dnf install stow
```

### Step 4: Deploy Dotfiles with Stow

The repository is structured for GNU Stow. Each directory (hypr, waybar, kitty, etc.) represents a "package" that can be symlinked to your home directory.

#### 🎯 Understanding the Structure

```
hyprland-dotfiles/
├── hypr/
│   └── .config/
│       └── hypr/              # → ~/.config/hypr/
├── waybar/
│   └── .config/
│       └── waybar/            # → ~/.config/waybar/
├── kitty/
│   └── .config/
│       └── kitty/             # → ~/.config/kitty/
├── fonts/
│   └── .local/
│       └── share/
│           └── fonts/         # → ~/.local/share/fonts/
└── ...
```

#### 📥 Deploy All Configurations

From the repository root directory:

```bash
# Deploy all configurations at once
stow hypr waybar kitty wofi swaync zellij fonts

# Or deploy individually
stow hypr        # Hyprland configuration
stow waybar      # Waybar status bar
stow kitty       # Kitty terminal
stow wofi        # Wofi launcher
stow swaync      # Notification center
stow zellij      # Terminal multiplexer
stow fonts       # Nerd Fonts
```

#### ⚠️ Handling Conflicts

If you have existing configurations, Stow will warn you about conflicts:

```bash
# Backup existing configs
mkdir -p ~/dotfiles-backup
mv ~/.config/hypr ~/dotfiles-backup/
mv ~/.config/waybar ~/dotfiles-backup/

# Then run stow again
stow hypr waybar
```

#### 🔄 Updating Dotfiles

When you pull updates from the repository:

```bash
git pull
stow -R hypr waybar kitty wofi swaync zellij fonts  # Restow to update symlinks
```

#### 🗑️ Removing Dotfiles

To uninstall (remove symlinks):

```bash
stow -D hypr waybar kitty wofi swaync zellij fonts
```

### Step 5: Set Up Wallpapers

```bash
# Create wallpaper directory
mkdir -p ~/Pictures/Wallpaper

# Add your wallpapers (jpg, png)
# cp /path/to/your/wallpapers/* ~/Pictures/Wallpaper/
```

### Step 6: Rebuild Font Cache

```bash
fc-cache -fv
```

### Step 7: Log Out and Select Hyprland

1. Log out of your current session
2. At the login screen, select **Hyprland** from the session menu
3. Log in and enjoy!

---

## ⚙️ Configuration

### 📁 Configuration Files

All configuration files are managed by **GNU Stow** and symlinked to your home directory:

| Package | Symlink Target | Purpose |
|---------|---------------|---------|
| `hypr/` | `~/.config/hypr/` | Hyprland compositor settings |
| `waybar/` | `~/.config/waybar/` | Status bar configuration |
| `kitty/` | `~/.config/kitty/` | Terminal emulator settings |
| `wofi/` | `~/.config/wofi/` | Application launcher theme |
| `swaync/` | `~/.config/swaync/` | Notification center styling |
| `zellij/` | `~/.config/zellij/` | Terminal multiplexer config |
| `fonts/` | `~/.local/share/fonts/` | Nerd Fonts installation |

### 🎨 Customizing Colors

The black & white theme is defined in various configuration files:

**Hyprland** (`~/.config/hypr/hyprland.conf`):
```conf
col.active_border = rgba(ffffffff) rgba(aaaaaaff) 45deg
col.inactive_border = rgba(333333aa)
```

**Waybar** (`~/.config/waybar/style.css`):
```css
* {
    background: #000000;
    color: #ffffff;
    border: 2px solid #ffffff;
}
```

**Kitty** (`~/.config/kitty/kitty.conf`):
```conf
foreground #ffffff
background #000000
```

### 🔧 Customizing Keybindings

Edit `~/.config/hypr/hyprland.conf`:

```conf
$mainMod = SUPER

bind = $mainMod, RETURN, exec, $terminal
bind = $mainMod, SPACE, exec, $menu
# Add your custom keybindings here
```

---

## ⌨️ Keybindings

### Essential

| Keybind | Action |
|---------|--------|
| `Super + Return` | Open terminal (Kitty) |
| `Super + Space` | Application launcher (Wofi) |
| `Super + Q` | Close active window |
| `Super + Shift + Q` | Power menu (logout/shutdown/restart) |
| `Super + Ctrl + L` | Lock screen |
| `Super + E` | File manager (Nautilus) |

### Window Management

| Keybind | Action |
|---------|--------|
| `Super + V` | Toggle floating mode |
| `Super + J` | Toggle split direction |
| `Super + H/L` | Move focus left/right |
| `Super + K/J` | Move focus up/down |
| `Super + Shift + H/L` | Resize window |

### Workspaces

| Keybind | Action |
|---------|--------|
| `Super + 1-9` | Switch to workspace 1-9 |
| `Super + Shift + 1-9` | Move window to workspace 1-9 |
| `Super + S` | Toggle scratchpad |
| `Super + Mouse Wheel` | Cycle workspaces |

### Screenshots

| Keybind | Action |
|---------|--------|
| `Print` | Screenshot area (with annotation) |
| `Shift + Print` | Screenshot fullscreen |
| `Alt + Print` | Screenshot active window |

### Multimedia

| Keybind | Action |
|---------|--------|
| `XF86AudioRaiseVolume` | Volume up (with OSD) |
| `XF86AudioLowerVolume` | Volume down (with OSD) |
| `XF86AudioMute` | Toggle mute |
| `XF86MonBrightnessUp` | Brightness up (with OSD) |
| `XF86MonBrightnessDown` | Brightness down (with OSD) |
| `XF86AudioPlay/Pause` | Play/pause media |
| `XF86AudioNext/Prev` | Next/previous track |

### System

| Keybind | Action |
|---------|--------|
| `Super + K` | Show keybindings cheatsheet |
| `Super + Ctrl + W` | Wallpaper picker |
| `Super + Shift + W` | Random wallpaper |
| `Super + Ctrl + M` | Monitor setup menu |
| `Super + Shift + R` | Reload Hyprland config |

---

## 🎯 Using GNU Stow

### What is GNU Stow?

GNU Stow is a symlink manager that makes it easy to manage dotfiles. Instead of copying files, it creates symbolic links from your repository to your home directory.

**Benefits:**
- ✅ Keep all dotfiles in one repository
- ✅ Easy version control with git
- ✅ Simple updates: just `git pull` and `stow -R`
- ✅ Clean uninstall with `stow -D`
- ✅ Selective deployment of configurations

### Basic Stow Commands

```bash
# Deploy a package (create symlinks)
stow <package-name>
stow hypr

# Deploy multiple packages
stow hypr waybar kitty

# Restow (update symlinks after changes)
stow -R hypr

# Remove/unstow (delete symlinks)
stow -D hypr

# Dry run (see what would happen)
stow -n hypr

# Verbose output
stow -v hypr
```

### Directory Structure for Stow

Each "package" directory mimics the structure from your home directory:

```
package-name/
└── .config/          # Will be linked to ~/.config/
    └── app-name/     # Will be linked to ~/.config/app-name/
        └── config    # Will be linked to ~/.config/app-name/config
```

### Example Workflow

```bash
# 1. Clone the repository
git clone https://github.com/yourusername/hyprland-dotfiles.git
cd hyprland-dotfiles

# 2. Deploy all configurations
stow hypr waybar kitty wofi swaync zellij fonts

# 3. Make changes to any config file
nano hypr/.config/hypr/hyprland.conf

# 4. Commit changes
git add .
git commit -m "Update Hyprland config"
git push

# 5. On another machine, pull and update
git pull
stow -R hypr  # Restow to update symlinks
```

---

## 🔌 Waybar Modules

The status bar includes:

- **Workspaces** - Visual indicator of active workspaces
- **Clock** - Date and time with calendar popup
- **Notifications** - Notification center toggle
- **Memory** - RAM usage indicator
- **Network** - WiFi/Ethernet status with SSID
- **Volume** - Audio level with device info
- **Battery** - Power status and percentage
- **Bluetooth** - Connection status and device list
- **TLP Mode** - Power profile (AC/Battery)
- **Night Light** - Blue light filter toggle
- **Caffeine** - Prevent screen lock toggle
- **DND** - Do Not Disturb mode
- **Wallpaper** - Random wallpaper selector

---

## 🛠️ Scripts

Custom scripts located in `~/.config/hypr/scripts/` and `~/.config/waybar/scripts/`:

| Script | Purpose |
|--------|---------|
| `auto-reload.sh` | Watch for config changes and reload Hyprland |
| `monitor-setup.sh` | Multi-monitor configuration manager |
| `lid-handler.sh` | Handle laptop lid open/close events |
| `screenshot.sh` | Screenshot capture with annotation |
| `wallpaper-picker.sh` | Interactive wallpaper selector |
| `wallpaper-random.sh` | Random wallpaper with transitions |
| `powermenu.sh` | System power options menu |
| `keybinds.sh` | Display keybindings cheatsheet |
| `osd-volume.sh` | Volume control with OSD |
| `osd-brightness.sh` | Brightness control with OSD |
| `caffeine.sh` | Toggle idle inhibitor |
| `tlp-mode.sh` | Switch TLP power modes |
| `hyprsunset-toggle.sh` | Blue light filter control |

---

## 🐛 Troubleshooting

### Hyprland Won't Start

Check logs:
```bash
journalctl --user -xe | grep hyprland
```

### Waybar Not Showing

```bash
# Kill and restart waybar
killall waybar
waybar &
```

### Fonts Not Displaying Icons

```bash
# Rebuild font cache
fc-cache -fv

# Verify fonts are installed
fc-list | grep "JetBrains"
```

### Screenshots Not Working

Check if tools are installed:
```bash
which grim slurp satty
```

### Audio Not Working

```bash
# Restart PipeWire
systemctl --user restart pipewire pipewire-pulse wireplumber
```

### Stow Conflicts

If Stow reports conflicts:
```bash
# Backup existing files
mkdir -p ~/config-backup
mv ~/.config/hypr ~/config-backup/

# Then restow
stow hypr
```

### Remove All Symlinks

```bash
cd ~/hyprland-dotfiles
stow -D hypr waybar kitty wofi swaync zellij fonts
```

---

## 📚 Resources

- [Hyprland Wiki](https://wiki.hyprland.org/)
- [Waybar Documentation](https://github.com/Alexays/Waybar/wiki)
- [GNU Stow Manual](https://www.gnu.org/software/stow/manual/stow.html)
- [Kitty Documentation](https://sw.kovidgoyal.net/kitty/)
- [Zellij Documentation](https://zellij.dev/)

---

## 🤝 Contributing

Contributions are welcome! Feel free to:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- [Hyprland](https://hyprland.org/) - Amazing Wayland compositor
- [JetBrains](https://www.jetbrains.com/lp/mono/) - Beautiful monospaced font
- [Nerd Fonts](https://www.nerdfonts.com/) - Patched fonts with icons
- The entire Linux/Wayland community

---

<div align="center">

**Made with ❤️ and ⌨️**

*Enjoy your minimalist black & white desktop!*

</div>
