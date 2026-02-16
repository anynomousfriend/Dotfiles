#!/bin/bash

# ============================================================================
# Hyprland Desktop Environment Installation Script for Fedora
# ============================================================================
# Installs packages required for the Hyprland desktop configuration
# ============================================================================

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_header() {
    echo -e "\n${BLUE}========================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}========================================${NC}\n"
}

print_success() { echo -e "${GREEN}✓${NC} $1"; }
print_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
print_error() { echo -e "${RED}✗${NC} $1"; }
print_info() { echo -e "${BLUE}ℹ${NC} $1"; }

# Check if running Fedora
if [ ! -f /etc/fedora-release ]; then
    print_error "This script is designed for Fedora. Exiting."
    exit 1
fi

print_header "Hyprland Desktop Environment Installer for Fedora"

if [ "$EUID" -eq 0 ]; then 
    print_error "Please do not run this script as root."
    exit 1
fi

# ============================================================================
# Step 1: System Update
# ============================================================================
print_header "Step 1: Updating System"
print_info "Updating system packages..."
sudo dnf upgrade -y --refresh
print_success "System updated"

# ============================================================================
# Step 2: Enable COPR Repositories
# ============================================================================
print_header "Step 2: Enabling COPR Repositories"

COPR_REPOS=(
    "solopasha/hyprland"    # Hyprland ecosystem
    "markupstart/SwayOSD"   # SwayOSD
    "varlad/zellij"        # Zellij
)

for repo in "${COPR_REPOS[@]}"; do
    print_info "Enabling COPR: $repo"
    sudo dnf copr enable -y "$repo"
    print_success "Enabled $repo"
done

# ============================================================================
# Step 3: Install Core Hyprland Packages
# ============================================================================
print_header "Step 3: Installing Hyprland Packages"

HYPRLAND_PACKAGES=(
    "hyprland"
    "hyprlock"
    "hypridle"
    "hyprpaper"
    "hyprpicker"
    "xdg-desktop-portal-hyprland"
)

for pkg in "${HYPRLAND_PACKAGES[@]}"; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done
print_success "Hyprland packages installed"

# ============================================================================
# Step 4: Install Wayland Tools
# ============================================================================
print_header "Step 4: Installing Wayland Tools"

WAYLAND_PACKAGES=(
    "waybar"
    "wofi"
    "SwayNotificationCenter"
    "swayosd"
    "grim"
    "slurp"
    "wl-clipboard"
    "wlsunset"
)

for pkg in "${WAYLAND_PACKAGES[@]}"; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done
print_success "Wayland tools installed"

# ============================================================================
# Step 5: Install Additional Tools (satty, cliphist)
# ============================================================================
print_header "Step 5: Installing Additional Tools"

for pkg in satty cliphist; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done

# Install swww (wallpaper daemon)
if ! command -v swww &> /dev/null; then
    print_info "Building swww from source..."
    sudo dnf install -y git cmake cargo gcc-c++ wayland-devel wayland-protocols-devel pixman-devel libxkbcommon-devel libinput-devel cairo-devel pango-devel gdk-pixbuf2-devel glib2-devel gtk3-devel
    cd /tmp
    rm -rf swww
    git clone https://github.com/Horus645/swww.git
    cd swww
    cargo build --release
    sudo cp target/release/swww /usr/local/bin/
    sudo cp target/release/swww-daemon /usr/local/bin/
    cd ~
    print_success "swww installed"
else
    print_info "swww already installed"
fi

# ============================================================================
# Step 6: Install Terminal Tools
# ============================================================================
print_header "Step 6: Installing Terminal Tools"

for pkg in kitty zellij neovim fzf; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done
print_success "Terminal tools installed"

# ============================================================================
# Step 7: Install Audio Tools
# ============================================================================
print_header "Step 7: Installing Audio Tools"

AUDIO_PACKAGES=(
    "pipewire"
    "pipewire-pulseaudio"
    "wireplumber"
    "pavucontrol"
    "playerctl"
)

for pkg in "${AUDIO_PACKAGES[@]}"; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done
print_success "Audio tools installed"

# ============================================================================
# Step 8: Install Power Management
# ============================================================================
print_header "Step 8: Installing Power Management"

for pkg in brightnessctl tlp tlp-rdw; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done

print_info "Enabling TLP..."
sudo systemctl enable tlp.service
sudo systemctl start tlp.service
print_success "Power management installed"

# ============================================================================
# Step 9: Install Network Tools
# ============================================================================
print_header "Step 9: Installing Network Tools"

for pkg in NetworkManager network-manager-applet bluez bluez-tools blueman; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done

print_info "Enabling Bluetooth..."
sudo systemctl enable bluetooth.service
sudo systemctl start bluetooth.service
print_success "Network tools installed"

# ============================================================================
# Step 10: Install Desktop Applications
# ============================================================================
print_header "Step 10: Installing Desktop Applications"

for pkg in nautilus polkit-gnome qt5-qtwayland qt6-qtwayland wlogout; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done

if ! rpm -q polkit-gnome &> /dev/null; then
    print_info "polkit-gnome not available, trying mate-polkit"
    sudo dnf install -y mate-polkit || print_warning "mate-polkit not available"
fi
print_success "Desktop applications installed"

# ============================================================================
# Step 11: Install Fonts
# ============================================================================
print_header "Step 11: Installing Fonts"

for pkg in google-noto-fonts google-noto-emoji-fonts fontawesome-fonts; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done
print_success "Fonts installed"

print_info "Nerd Fonts: cp -r fonts/.local/share/fonts/* ~/.local/share/fonts/ && fc-cache -fv"

# ============================================================================
# Step 12: Install Utilities
# ============================================================================
print_header "Step 12: Installing Utilities"

for pkg in jq inotify-tools xdg-utils xdg-user-dirs polkit libnotify ImageMagick curl git; do
    if rpm -q "$pkg" &> /dev/null; then
        print_info "$pkg already installed"
    else
        sudo dnf install -y "$pkg" || print_warning "$pkg not available"
    fi
done
print_success "Utilities installed"

# ============================================================================
# Step 13: Post-Installation Setup
# ============================================================================
print_header "Step 13: Post-Installation Setup"

mkdir -p ~/Pictures/Screenshots ~/Pictures/Wallpaper ~/.config
xdg-user-dirs-update

print_info "Enabling user services..."
systemctl --user enable --now pipewire pipewire-pulse wireplumber
print_success "Setup complete"

# ============================================================================
# Installation Complete
# ============================================================================
print_header "Installation Complete!"

echo ""
print_success "All packages installed!"
echo ""
echo "Next steps:"
echo "  1. Copy configs: cp -r hypr/.config/hypr ~/.config/"
echo "  2. Install fonts: cp -r fonts/.local/share/fonts/* ~/.local/share/fonts/ && fc-cache -fv"
echo "  3. Log out and select Hyprland"
echo ""
print_success "Enjoy!"
echo ""
