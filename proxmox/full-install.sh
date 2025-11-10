#!/bin/bash
################################################################################
# Digital Dakwah Superfile - Enhanced Proxmox Edition Installer
# Organization: iampowerangers
# Version: 2.0.0
# 
# Features:
# - Auto-detects OS, architecture, and shell
# - Installs all dependencies (neovim, zoxide, nerd fonts, exiftool)
# - Proxmox integration scripts
# - Comprehensive error handling
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() { echo -e "${BLUE}ℹ${NC} $1"; }
log_success() { echo -e "${GREEN}✓${NC} $1"; }
log_warning() { echo -e "${YELLOW}⚠${NC} $1"; }
log_error() { echo -e "${RED}✗${NC} $1"; }

echo "======================================================================"
echo "   DIGITAL DAKWAH SUPERFILE - ENHANCED INSTALLER v2.0.0"
echo "======================================================================"
echo ""

################################################################################
# SYSTEM DETECTION
################################################################################

log_info "Detecting system configuration..."

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_NAME=$ID
    OS_VERSION=$VERSION_ID
    OS_PRETTY=$PRETTY_NAME
else
    log_error "Cannot detect OS. /etc/os-release not found"
    exit 1
fi

# Detect architecture
ARCH=$(uname -m)
case "$ARCH" in
    x86_64)  ARCH_TYPE="amd64"; ARCH_GO="amd64" ;;
    aarch64) ARCH_TYPE="arm64"; ARCH_GO="arm64" ;;
    armv7l)  ARCH_TYPE="armv7"; ARCH_GO="arm" ;;
    *)       log_error "Unsupported architecture: $ARCH"; exit 1 ;;
esac

# Detect shell
CURRENT_SHELL=$(basename "$SHELL")
case "$CURRENT_SHELL" in
    bash) SHELL_RC="$HOME/.bashrc" ;;
    zsh)  SHELL_RC="$HOME/.zshrc" ;;
    fish) SHELL_RC="$HOME/.config/fish/config.fish" ;;
    *)    SHELL_RC="$HOME/.bashrc"; log_warning "Unknown shell: $CURRENT_SHELL, defaulting to bash" ;;
esac

# Display detected configuration
log_success "System detected:"
echo "  OS:           $OS_PRETTY"
echo "  Architecture: $ARCH ($ARCH_TYPE)"
echo "  Shell:        $CURRENT_SHELL"
echo "  Shell RC:     $SHELL_RC"
echo ""

################################################################################
# DEPENDENCY FUNCTIONS
################################################################################

install_neovim() {
    log_info "Installing Neovim (latest stable via AppImage)..."
    
    # Check if already installed
    if command -v nvim &>/dev/null; then
        NVIM_VERSION=$(nvim --version | head -1)
        log_warning "Neovim already installed: $NVIM_VERSION"
        read -p "Reinstall latest version? (y/n): " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && return 0
    fi
    
    # Install libfuse2 (required for AppImage)
    if [ "$OS_NAME" = "ubuntu" ] || [ "$OS_NAME" = "debian" ]; then
        sudo apt update -qq
        sudo apt install -y libfuse2 curl
    fi
    
    # Download latest Neovim AppImage
    NVIM_URL="https://github.com/neovim/neovim/releases/latest/download/nvim.appimage"
    TMP_DIR=$(mktemp -d)
    
    log_info "Downloading Neovim AppImage..."
    curl -fsSL "$NVIM_URL" -o "$TMP_DIR/nvim.appimage"
    
    # Make executable
    chmod +x "$TMP_DIR/nvim.appimage"
    
    # Test if it works
    if "$TMP_DIR/nvim.appimage" --version &>/dev/null; then
        # Move to /usr/local/bin
        sudo mv "$TMP_DIR/nvim.appimage" /usr/local/bin/nvim
        log_success "Neovim installed: $(nvim --version | head -1)"
        
        # Create aliases in shell RC
        if ! grep -q "alias vi='nvim'" "$SHELL_RC"; then
            echo "" >> "$SHELL_RC"
            echo "# Neovim aliases" >> "$SHELL_RC"
            echo "alias vi='nvim'" >> "$SHELL_RC"
            echo "alias vim='nvim'" >> "$SHELL_RC"
            log_success "Added nvim aliases to $SHELL_RC"
        fi
    else
        log_error "Neovim AppImage failed to run. Trying package manager..."
        if [ "$OS_NAME" = "ubuntu" ] || [ "$OS_NAME" = "debian" ]; then
            sudo apt install -y neovim
        fi
    fi
    
    rm -rf "$TMP_DIR"
}

install_zoxide() {
    log_info "Installing zoxide (smarter cd command)..."
    
    # Check if already installed
    if command -v zoxide &>/dev/null; then
        ZOXIDE_VERSION=$(zoxide --version)
        log_warning "zoxide already installed: $ZOXIDE_VERSION"
        return 0
    fi
    
    # Install via official script
    log_info "Downloading and installing zoxide..."
    curl -sSfL https://raw.githubusercontent.com/ajeetdsouza/zoxide/main/install.sh | sh
    
    # Add to PATH if needed
    if [ -d "$HOME/.local/bin" ] && [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$SHELL_RC"
    fi
    
    # Add zoxide init to shell RC
    if ! grep -q "zoxide init" "$SHELL_RC"; then
        echo "" >> "$SHELL_RC"
        echo "# zoxide - smarter cd" >> "$SHELL_RC"
        case "$CURRENT_SHELL" in
            bash)
                echo 'eval "$(zoxide init bash)"' >> "$SHELL_RC"
                ;;
            zsh)
                echo 'eval "$(zoxide init zsh)"' >> "$SHELL_RC"
                ;;
            fish)
                echo 'zoxide init fish | source' >> "$SHELL_RC"
                ;;
        esac
        log_success "Added zoxide initialization to $SHELL_RC"
    fi
    
    log_success "zoxide installed successfully"
}

install_nerd_fonts() {
    log_info "Installing Nerd Fonts..."
    
    # Check if fonts directory exists
    FONTS_DIR="$HOME/.local/share/fonts"
    mkdir -p "$FONTS_DIR"
    
    # Check if Nerd Fonts already installed
    if fc-list | grep -q "Nerd Font"; then
        log_warning "Nerd Fonts already installed"
        read -p "Reinstall? (y/n): " -n 1 -r
        echo
        [[ ! $REPLY =~ ^[Yy]$ ]] && return 0
    fi
    
    # Clone nerd-fonts-installer if available
    if [ -d "$HOME/nerd-fonts-installer" ]; then
        log_info "Using existing nerd-fonts-installer..."
        cd "$HOME/nerd-fonts-installer"
        git pull -q
    else
        log_info "Cloning iampowerangers/nerd-fonts-installer..."
        git clone -q https://github.com/iampowerangers/nerd-fonts-installer.git "$HOME/nerd-fonts-installer"
        cd "$HOME/nerd-fonts-installer"
    fi
    
    # Check if installer script exists
    if [ -f "install.sh" ]; then
        log_info "Running nerd-fonts-installer..."
        chmod +x install.sh
        ./install.sh --auto "JetBrainsMono,FiraCode,Hack"
    else
        # Fallback: Manual installation of popular fonts
        log_info "Fallback: Installing JetBrainsMono Nerd Font manually..."
        FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.zip"
        TMP_DIR=$(mktemp -d)
        
        curl -fsSL "$FONT_URL" -o "$TMP_DIR/JetBrainsMono.zip"
        unzip -q "$TMP_DIR/JetBrainsMono.zip" -d "$TMP_DIR/JetBrainsMono"
        
        # Copy only TTF files
        find "$TMP_DIR/JetBrainsMono" -name "*.ttf" -exec cp {} "$FONTS_DIR/" \;
        
        rm -rf "$TMP_DIR"
    fi
    
    # Refresh font cache
    if command -v fc-cache &>/dev/null; then
        fc-cache -f "$FONTS_DIR"
        log_success "Font cache refreshed"
    fi
    
    log_success "Nerd Fonts installed to $FONTS_DIR"
    log_info "Note: You may need to restart your terminal and configure it to use a Nerd Font"
}

install_exiftool() {
    log_info "Installing exiftool (metadata plugin)..."
    
    # Check if already installed
    if command -v exiftool &>/dev/null; then
        EXIFTOOL_VERSION=$(exiftool -ver)
        log_warning "exiftool already installed: v$EXIFTOOL_VERSION"
        return 0
    fi
    
    # Install via package manager
    if [ "$OS_NAME" = "ubuntu" ] || [ "$OS_NAME" = "debian" ]; then
        sudo apt install -y libimage-exiftool-perl
    elif [ "$OS_NAME" = "fedora" ] || [ "$OS_NAME" = "rhel" ]; then
        sudo dnf install -y perl-Image-ExifTool
    elif [ "$OS_NAME" = "arch" ]; then
        sudo pacman -S --noconfirm perl-image-exiftool
    else
        log_warning "Unknown package manager, attempting to install from source..."
        
        # Install from CPAN as fallback
        if command -v cpan &>/dev/null; then
            sudo cpan Image::ExifTool
        else
            log_error "Cannot install exiftool. Please install manually."
            return 1
        fi
    fi
    
    log_success "exiftool installed: v$(exiftool -ver)"
}

install_basic_deps() {
    log_info "Installing basic dependencies..."
    
    if [ "$OS_NAME" = "ubuntu" ] || [ "$OS_NAME" = "debian" ]; then
        sudo apt update -qq
        sudo apt install -y \
            bat \
            jq \
            tree \
            git \
            curl \
            wget \
            unzip \
            fontconfig
        
        # Create bat symlink if needed (Ubuntu uses batcat)
        if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
            sudo ln -sf /usr/bin/batcat /usr/bin/bat
            log_success "Created bat symlink"
        fi
        
    elif [ "$OS_NAME" = "fedora" ] || [ "$OS_NAME" = "rhel" ]; then
        sudo dnf install -y bat jq tree git curl wget unzip fontconfig
        
    elif [ "$OS_NAME" = "arch" ]; then
        sudo pacman -S --noconfirm bat jq tree git curl wget unzip fontconfig
    fi
    
    log_success "Basic dependencies installed"
}

################################################################################
# MAIN INSTALLATION
################################################################################

main() {
    # Step 1: Check requirements
    log_info "Checking build requirements..."
    
    if ! command -v go &>/dev/null; then
        log_error "Go is not installed. Please install Go first:"
        echo "  Ubuntu/Debian: sudo apt install golang-go"
        echo "  Or download from: https://go.dev/dl/"
        exit 1
    fi
    
    log_success "Go found: $(go version)"
    echo ""
    
    # Step 2: Install all dependencies
    read -p "Install all dependencies? (neovim, zoxide, nerd fonts, exiftool) (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        install_basic_deps
        echo ""
        install_neovim
        echo ""
        install_zoxide
        echo ""
        install_nerd_fonts
        echo ""
        install_exiftool
        echo ""
    else
        log_info "Skipping dependency installation"
        install_basic_deps  # Always install basic deps
        echo ""
    fi
    
    # Step 3: Build Superfile
    log_info "Building Superfile..."
    cd "$(dirname "$0")/.."  # Go to superfile root
    ./build.sh
    log_success "Build complete"
    echo ""
    
    # Step 4: Install binary
    log_info "Installing Superfile binary..."
    sudo cp bin/spf /usr/local/bin/
    sudo chmod +x /usr/local/bin/spf
    log_success "Binary installed to /usr/local/bin/spf"
    echo ""
    
    # Step 5: Install Proxmox scripts
    log_info "Installing Proxmox helper scripts..."
    mkdir -p ~/bin
    
    if [ -d "proxmox/scripts" ]; then
        cp proxmox/scripts/* ~/bin/
        chmod +x ~/bin/*
        log_success "Installed $(ls proxmox/scripts | wc -l) Proxmox scripts"
    else
        log_warning "Proxmox scripts directory not found, skipping..."
    fi
    
    # Add ~/bin to PATH if not already
    if [[ ":$PATH:" != *":$HOME/bin:"* ]]; then
        echo '' >> "$SHELL_RC"
        echo '# Digital Dakwah Superfile scripts' >> "$SHELL_RC"
        echo 'export PATH="$HOME/bin:$PATH"' >> "$SHELL_RC"
        log_success "Added ~/bin to PATH in $SHELL_RC"
    fi
    echo ""
    
    # Step 6: Initialize configuration
    log_info "Initializing configuration..."
    
    # Run spf to create config directory
    spf --version &>/dev/null || true
    timeout 1s spf /tmp 2>/dev/null || true
    
    # Copy Digital Dakwah configs if available
    if [ -d "proxmox/configs" ]; then
        mkdir -p ~/.config/superfile
        cp -n proxmox/configs/config.toml ~/.config/superfile/ 2>/dev/null || true
        cp -n proxmox/configs/hotkeys.toml ~/.config/superfile/ 2>/dev/null || true
        log_success "Digital Dakwah configurations applied"
    fi
    echo ""
    
    # Step 7: Set default editor
    if ! grep -q "export EDITOR=" "$SHELL_RC"; then
        echo '' >> "$SHELL_RC"
        echo '# Default editor' >> "$SHELL_RC"
        echo 'export EDITOR=nvim' >> "$SHELL_RC"
        log_success "Set EDITOR=nvim in $SHELL_RC"
    fi
    echo ""
    
    # Step 8: Final summary
    echo "======================================================================"
    echo "   ✓ INSTALLATION COMPLETE!"
    echo "======================================================================"
    echo ""
    echo "Installed components:"
    echo "  ✓ Superfile v1.4.0 - Digital Dakwah Edition"
    echo "  ✓ Catppuccin theme (default)"
    echo "  ✓ Vim hotkeys pre-configured"
    echo "  ✓ Neovim: $(command -v nvim && nvim --version | head -1 || echo 'not installed')"
    echo "  ✓ zoxide: $(command -v zoxide && zoxide --version || echo 'not installed')"
    echo "  ✓ Nerd Fonts: $(fc-list | grep -c "Nerd Font" || echo '0') fonts installed"
    echo "  ✓ exiftool: $(command -v exiftool && echo "v$(exiftool -ver)" || echo 'not installed')"
    echo "  ✓ bat: $(bat --version 2>/dev/null || echo 'not installed')"
    echo "  ✓ jq: $(jq --version 2>/dev/null || echo 'not installed')"
    echo ""
    
    if [ -d "proxmox/scripts" ]; then
        echo "Proxmox helper scripts:"
        ls ~/bin/{pve-status,pct-enter,mount-status,vm-list,spf-*,verify-*} 2>/dev/null | \
            xargs -n1 basename | sed 's/^/  • /'
        echo ""
    fi
    
    echo "Quick start:"
    echo "  1. Reload shell: source $SHELL_RC"
    echo "  2. Launch: spf"
    echo "  3. Help: spf-help"
    echo "  4. Verify: verify-superfile"
    echo ""
    echo "Proxmox tools (from within Superfile):"
    echo "  :pve-status     # Infrastructure dashboard"
    echo "  :mount-status   # Filesystem monitor"
    echo "  :vm-list        # VM overview"
    echo ""
    echo "Documentation:"
    echo "  https://github.com/iampowerangers/superfile/tree/digitaldakwah"
    echo ""
    echo "======================================================================"
}

# Run main installation
main
INSTALL_SCRIPT

chmod +x proxmox/full-install.sh

