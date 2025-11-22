#!/bin/bash
################################################################################
# Kali AI Assistant - One-Click Installer
#
# This script installs Claude Desktop for Linux with Kali AI enhancements
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Banner
clear
echo -e "${CYAN}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║                                                               ║
║    ██╗  ██╗ █████╗ ██╗     ██╗     █████╗ ██╗               ║
║    ██║ ██╔╝██╔══██╗██║     ██║    ██╔══██╗██║               ║
║    █████╔╝ ███████║██║     ██║    ███████║██║               ║
║    ██╔═██╗ ██╔══██║██║     ██║    ██╔══██║██║               ║
║    ██║  ██╗██║  ██║███████╗██║    ██║  ██║██║               ║
║    ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝    ╚═╝  ╚═╝╚═╝               ║
║                                                               ║
║         AI Assistant - One-Click Installer                   ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_step() {
    echo -e "\n${PURPLE}==>${NC} ${CYAN}$1${NC}\n"
}

# Check if running as root
if [ "$EUID" -eq 0 ]; then
    print_error "Please do not run as root. Run as a regular user."
    print_info "Sudo will be used when needed for system packages."
    exit 1
fi

print_step "Welcome to Kali AI Assistant Installer"
echo
print_info "This installer will:"
echo "  1. Build Claude Desktop for Linux (DEB package)"
echo "  2. Install Claude Desktop"
echo "  3. Configure MCP servers for security testing"
echo "  4. Set up Kali Linux optimizations"
echo
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    exit 1
fi

# Step 1: Build Claude Desktop
print_step "Step 1: Building Claude Desktop for Linux"

if [ ! -f "./build.sh" ]; then
    print_error "build.sh not found. Please run this from the claude-desktop-debian directory."
    exit 1
fi

print_info "Running build script..."
bash ./build.sh --arch amd64

print_success "Claude Desktop build complete"

# Step 2: Install Claude Desktop
print_step "Step 2: Installing Claude Desktop"

DEB_FILE=$(find . -name "claude-desktop*.deb" -type f | sort | tail -n 1)

if [ -z "$DEB_FILE" ]; then
    print_error "No .deb file found. Build may have failed."
    exit 1
fi

print_info "Installing $DEB_FILE..."
sudo dpkg -i "$DEB_FILE" || sudo apt-get install -f -y

print_success "Claude Desktop installed"

# Step 3: Configure MCP Servers
print_step "Step 3: Setting up Kali AI Integration"

if [ -f "./scripts/kali-integration/setup-kali-ai.sh" ]; then
    print_info "Running Kali AI setup..."
    bash ./scripts/kali-integration/setup-kali-ai.sh
else
    print_error "Kali AI setup script not found"
    print_info "Skipping MCP configuration"
fi

# Step 4: Final setup
print_step "Installation Complete!"

echo
print_success "═══════════════════════════════════════════════════════════"
print_success "    Kali AI Assistant is ready to use!"
print_success "═══════════════════════════════════════════════════════════"
echo
print_info "Quick Start:"
echo "  1. Run 'claude-desktop' to start the application"
echo "  2. Use 'kali-ai-mcp status' to check MCP configuration"
echo "  3. Use 'kali-ai-mcp' for interactive MCP management"
echo
print_info "Features:"
echo "  ✓ Claude Desktop optimized for Kali Linux"
echo "  ✓ Desktop Commander MCP (terminal & file access)"
echo "  ✓ Project Astro MCP (Kali security tools)"
echo "  ✓ HexStrike AI MCP (150+ pentesting tools)"
echo
print_info "Documentation:"
echo "  • README.md - Full documentation"
echo "  • docs/KALI_AI_GUIDE.md - Kali AI features guide"
echo
print_success "Happy hacking! 🛡️"
echo
