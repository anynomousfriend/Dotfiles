#!/bin/bash

# ============================================================================
# Hyprland Desktop Environment Installation Script for Fedora
# ============================================================================
# This script installs all required packages for the Hyprland setup including:
# - Hyprland compositor and related tools
# - Terminal emulator (Kitty) and shell tools (Zellij)
# - Application launcher (Wofi)
# - Status bar (Waybar)
# - Notification daemon (SwayNC)
# - Screenshot and wallpaper tools
# - Audio, brightness, and power management utilities
# - Required fonts (Nerd Fonts)
# ============================================================================

set -e  # Exit on error

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored messages
print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

# Check if running Fedora
if [ ! -f /etc/fedora-release ]; then
    print_error "This script is designed for Fedora. Exiting."
    exit 1
fi

print_header "Hyprland Desktop Environment Installer for Fedora"

# Check if running as root
if [ "$EUID" -eq 0 ]; then 
    print_error "Please do not run this script as root. It will use sudo when needed."
    exit 1
fi

# ============================================================================
# Step 1: System Update
# ============================================================================
print_header "Step 1: Updating System"
print_info "Updating system packages..."
sudo dnf upgrade -y --refresh
print_success "System updated successfully"

# ============================================================================
# Step 2: Enable COPR Repositories
# ============================================================================
print_header "Step 2: Enabling COPR Repositories"

# Enable COPR repos for Hyprland and related packages
COPR_REPOS=(
    "solopasha/hyprland"  # Hyprland and ecosystem
)

for repo in "${COPR_REPOS[@]}"; do
    print_info "Enabling COPR repository: $repo"
    sudo dnf copr enable -y "$repo"
    print_success "Enabled $repo"
done

# ============================================================================
# Step 3: Install Core Hyprland Packages
# ============================================================================
print_header "Step 3: Installing Core Hyprland Packages"

HYPRLAND_PACKAGES=(
    "hyprland"              # Hyprland compositor
    "hyprlock"              # Screen locker
    "hypridle"              # Idle daemon
    "hyprpaper"             # Wallpaper utility (alternative to swww)
    "hyprcursor"            # Cursor theme manager
    "hyprpicker"            # Color picker
    "xdg-desktop-portal-hyprland"  # Desktop portal for screen sharing
)

print_info "Installing Hyprland core packages..."
sudo dnf install -y "${HYPRLAND_PACKAGES[@]}"
print_success "Hyprland core packages installed"

# ============================================================================
# Step 4: Install Wayland Tools and Utilities
# ============================================================================
print_header "Step 4: Installing Wayland Tools"

WAYLAND_PACKAGES=(
    "waybar"                # Status bar
    "wofi"                  # Application launcher
    "swaync"                # Notification daemon (SwayNotificationCenter)
    "swayosd"               # On-screen display for volume/brightness
    "swww"                  # Wallpaper daemon with transitions
    "grim"                  # Screenshot utility
    "slurp"                 # Region selector for screenshots
    "satty"                 # Screenshot annotation tool
    "wl-clipboard"          # Clipboard utilities for Wayland
    "cliphist"              # Clipboard manager
    "wlsunset"              # Blue light filter (alternative, hyprsunset may need to be built)
)

print_info "Installing Wayland tools and utilities..."
sudo dnf install -y "${WAYLAND_PACKAGES[@]}"
print_success "Wayland tools installed"

# ============================================================================
# Step 5: Install Terminal and Shell Tools
# ============================================================================
print_header "Step 5: Installing Terminal and Shell Tools"

TERMINAL_PACKAGES=(
    "kitty"                 # Terminal emulator
    "zellij"                # Terminal multiplexer
    "zsh"                   # Shell
)

print_info "Installing terminal and shell tools..."
sudo dnf install -y "${TERMINAL_PACKAGES[@]}"
print_success "Terminal tools installed"

# ============================================================================
# Step 6: Install Audio and Multimedia
# ============================================================================
print_header "Step 6: Installing Audio and Multimedia Tools"

AUDIO_PACKAGES=(
    "pipewire"              # Audio server
    "pipewire-pulseaudio"   # PulseAudio compatibility
    "wireplumber"           # Session manager for PipeWire
    "pavucontrol"           # PulseAudio volume control GUI
    "playerctl"             # Media player controller
)

print_info "Installing audio and multimedia packages..."
sudo dnf install -y "${AUDIO_PACKAGES[@]}"
print_success "Audio packages installed"

# ============================================================================
# Step 7: Install Brightness and Power Management
# ============================================================================
print_header "Step 7: Installing Brightness and Power Management"

POWER_PACKAGES=(
    "brightnessctl"         # Brightness control
    "tlp"                   # Power management
    "tlp-rdw"               # TLP Radio Device Wizard
)

print_info "Installing power management packages..."
sudo dnf install -y "${POWER_PACKAGES[@]}"
print_success "Power management packages installed"

# Enable and start TLP service
print_info "Enabling TLP service..."
sudo systemctl enable tlp.service
sudo systemctl start tlp.service
print_success "TLP service enabled"

# ============================================================================
# Step 8: Install Network Tools
# ============================================================================
print_header "Step 8: Installing Network Tools"

NETWORK_PACKAGES=(
    "NetworkManager"        # Network manager
    "network-manager-applet" # Network manager applet (nm-applet)
    "bluez"                 # Bluetooth support
    "bluez-tools"           # Bluetooth tools
    "blueman"               # Bluetooth manager GUI
)

print_info "Installing network tools..."
sudo dnf install -y "${NETWORK_PACKAGES[@]}"
print_success "Network tools installed"

# Enable Bluetooth service
print_info "Enabling Bluetooth service..."
sudo systemctl enable bluetooth.service
sudo systemctl start bluetooth.service
print_success "Bluetooth service enabled"

# ============================================================================
# Step 9: Install File Manager and Desktop Applications
# ============================================================================
print_header "Step 9: Installing Desktop Applications"

DESKTOP_PACKAGES=(
    "nautilus"              # GNOME Files (file manager)
    "polkit-gnome"          # PolicyKit authentication agent
    "qt5-qtwayland"         # Qt5 Wayland support
    "qt6-qtwayland"         # Qt6 Wayland support
)

print_info "Installing desktop applications..."
sudo dnf install -y "${DESKTOP_PACKAGES[@]}"
print_success "Desktop applications installed"

# ============================================================================
# Step 10: Install Fonts
# ============================================================================
print_header "Step 10: Installing Fonts"

FONT_PACKAGES=(
    "google-noto-fonts"     # Noto fonts
    "google-noto-emoji-fonts" # Emoji support
    "google-noto-sans-fonts"
    "google-noto-serif-fonts"
    "fontawesome-fonts"     # Font Awesome icons
)

print_info "Installing fonts..."
sudo dnf install -y "${FONT_PACKAGES[@]}"
print_success "System fonts installed"

# Install Nerd Fonts (JetBrains Mono and Fira Mono already in fonts/ directory)
print_info "Nerd Fonts (JetBrains Mono, Fira Mono) are included in the fonts/ directory"
print_info "To install them, copy the fonts/.local/share/fonts/ to your ~/.local/share/fonts/"
print_warning "Run: cp -r fonts/.local/share/fonts/* ~/.local/share/fonts/ && fc-cache -fv"

# ============================================================================
# Step 11: Install Additional Utilities
# ============================================================================
print_header "Step 11: Installing Additional Utilities"

UTILITY_PACKAGES=(
    "jq"                    # JSON processor (used in scripts)
    "inotify-tools"         # File watching (for auto-reload)
    "xdg-utils"             # XDG utilities
    "xdg-user-dirs"         # User directories
    "polkit"                # PolicyKit
)

print_info "Installing additional utilities..."
sudo dnf install -y "${UTILITY_PACKAGES[@]}"
print_success "Additional utilities installed"

# ============================================================================
# Step 12: Optional Packages
# ============================================================================
print_header "Step 12: Optional Packages"

print_info "The following optional packages can enhance your experience:"
echo ""
echo "  - firefox               (Web browser)"
echo "  - thunderbird           (Email client)"
echo "  - code                  (Visual Studio Code)"
echo "  - vlc                   (Media player)"
echo "  - gimp                  (Image editor)"
echo "  - inkscape              (Vector graphics editor)"
echo ""
read -p "Would you like to install Firefox? (y/N): " install_firefox
if [[ "$install_firefox" =~ ^[Yy]$ ]]; then
    sudo dnf install -y firefox
    print_success "Firefox installed"
fi

# ============================================================================
# Step 13: Post-Installation Setup
# ============================================================================
print_header "Step 13: Post-Installation Setup"

# Create necessary directories
print_info "Creating necessary directories..."
mkdir -p ~/Pictures/Screenshots
mkdir -p ~/Pictures/Wallpaper
mkdir -p ~/.config
print_success "Directories created"

# Set up user directories
print_info "Setting up user directories..."
xdg-user-dirs-update
print_success "User directories configured"

# ============================================================================
# Step 14: hyprsunset Installation (Manual Build)
# ============================================================================
print_header "Step 14: hyprsunset (Blue Light Filter)"

print_warning "hyprsunset may need to be built from source"
print_info "Alternative: wlsunset has been installed and can be used instead"
echo ""
read -p "Would you like to try installing hyprsunset from source? (y/N): " install_hyprsunset
if [[ "$install_hyprsunset" =~ ^[Yy]$ ]]; then
    print_info "Installing build dependencies..."
    sudo dnf install -y git cmake gcc-c++ wayland-devel wayland-protocols-devel
    
    print_info "Cloning hyprsunset repository..."
    cd /tmp
    git clone https://github.com/hyprwm/hyprsunset.git
    cd hyprsunset
    
    print_info "Building hyprsunset..."
    cmake -B build
    cmake --build build
    
    print_info "Installing hyprsunset..."
    sudo cmake --install build
    
    cd ~
    print_success "hyprsunset installed successfully"
else
    print_info "Skipping hyprsunset installation. You can use wlsunset instead."
    print_info "To use wlsunset, replace 'hyprsunset' commands with 'wlsunset' in the scripts"
fi

# ============================================================================
# Installation Complete
# ============================================================================
print_header "Installation Complete!"

echo ""
print_success "All packages have been installed successfully!"
echo ""
print_info "Next Steps:"
echo ""
echo "  1. Copy configuration files to ~/.config/"
echo "     Example: cp -r hypr/.config/hypr ~/.config/"
echo "              cp -r waybar/.config/waybar ~/.config/"
echo "              cp -r kitty/.config/kitty ~/.config/"
echo "              cp -r wofi/.config/wofi ~/.config/"
echo "              cp -r swaync/.config/swaync ~/.config/"
echo "              cp -r zellij/.config/zellij ~/.config/"
echo ""
echo "  2. Install Nerd Fonts:"
echo "     cp -r fonts/.local/share/fonts/* ~/.local/share/fonts/"
echo "     fc-cache -fv"
echo ""
echo "  3. Log out and select 'Hyprland' from your display manager"
echo ""
echo "  4. If using GDM, you may need to enable Wayland sessions:"
echo "     sudo nano /etc/gdm/custom.conf"
echo "     (Comment out WaylandEnable=false if present)"
echo ""
print_warning "Note: Some features may require additional configuration"
print_info "Refer to the configuration files for customization options"
echo ""
print_success "Enjoy your new Hyprland desktop environment!"
echo ""
