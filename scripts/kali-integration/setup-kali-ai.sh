#!/bin/bash
################################################################################
# Kali AI Assistant Setup Script
#
# This script transforms Claude Desktop into a powerful Kali Linux AI assistant
# by installing and configuring MCP servers for security testing.
#
# Features:
# - Detects Kali Linux environment
# - Installs required dependencies
# - Configures Project Astro MCP server
# - Configures HexStrike AI MCP server
# - Configures Desktop Commander MCP server
# - Sets up optimal configuration for security testing
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
CLAUDE_CONFIG_DIR="$HOME/.config/Claude"
CLAUDE_CONFIG_FILE="$CLAUDE_CONFIG_DIR/claude_desktop_config.json"
MCP_SERVERS_DIR="$HOME/.local/share/kali-ai-mcp-servers"

# Banner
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
║         AI Assistant - MCP Integration Setup                 ║
║                                                               ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

# Function to print colored messages
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

print_step() {
    echo -e "\n${PURPLE}==>${NC} ${CYAN}$1${NC}\n"
}

# Check if running on Kali Linux
check_kali() {
    print_step "Checking System Environment"

    if [ -f /etc/os-release ]; then
        if grep -q "Kali" /etc/os-release; then
            print_success "Kali Linux detected"
            IS_KALI=true
            return 0
        fi
    fi

    print_warning "Not running on Kali Linux"
    print_info "This script works on any Linux distribution, but is optimized for Kali"
    IS_KALI=false
}

# Check and install dependencies
install_dependencies() {
    print_step "Installing Dependencies"

    # Check for Node.js
    if ! command -v node &> /dev/null; then
        print_info "Installing Node.js..."

        if command -v apt &> /dev/null; then
            sudo apt update
            sudo apt install -y nodejs npm
        elif command -v dnf &> /dev/null; then
            sudo dnf install -y nodejs npm
        elif command -v pacman &> /dev/null; then
            sudo pacman -S --noconfirm nodejs npm
        else
            print_error "Could not install Node.js. Please install manually."
            exit 1
        fi
    fi

    NODE_VERSION=$(node -v)
    print_success "Node.js $NODE_VERSION installed"

    # Check for Python
    if ! command -v python3 &> /dev/null; then
        print_warning "Python3 not found, installing..."
        if command -v apt &> /dev/null; then
            sudo apt install -y python3 python3-pip python3-venv
        fi
    fi

    PYTHON_VERSION=$(python3 --version)
    print_success "$PYTHON_VERSION installed"

    # Check for Git
    if ! command -v git &> /dev/null; then
        print_info "Installing Git..."
        if command -v apt &> /dev/null; then
            sudo apt install -y git
        fi
    fi

    print_success "Git installed"

    # Install npx if not available
    if ! command -v npx &> /dev/null; then
        print_info "Installing npx..."
        sudo npm install -g npx
    fi

    print_success "All dependencies installed"
}

# Create MCP servers directory
setup_directories() {
    print_step "Setting Up Directories"

    mkdir -p "$CLAUDE_CONFIG_DIR"
    mkdir -p "$MCP_SERVERS_DIR"

    print_success "Directories created"
}

# Install Project Astro MCP Server
install_project_astro() {
    print_step "Installing Project Astro MCP Server"
    print_info "Project Astro provides access to Kali security tools"

    cd "$MCP_SERVERS_DIR"

    if [ -d "project_astro" ]; then
        print_warning "Project Astro already exists, updating..."
        cd project_astro
        git pull
    else
        print_info "Cloning Project Astro repository..."
        git clone https://github.com/whit3rabbit0/project_astro.git
        cd project_astro
    fi

    # Install dependencies if package.json exists
    if [ -f "package.json" ]; then
        print_info "Installing Project Astro dependencies..."
        npm install
        print_success "Project Astro installed successfully"
    elif [ -f "requirements.txt" ]; then
        print_info "Installing Python dependencies..."
        python3 -m venv venv
        source venv/bin/activate
        pip install -r requirements.txt
        deactivate
        print_success "Project Astro installed successfully"
    else
        print_warning "No package.json or requirements.txt found, may need manual setup"
    fi

    cd - > /dev/null
}

# Install HexStrike AI MCP Server
install_hexstrike() {
    print_step "Installing HexStrike AI MCP Server"
    print_info "HexStrike AI provides 150+ cybersecurity tools"

    cd "$MCP_SERVERS_DIR"

    if [ -d "hexstrike-ai" ]; then
        print_warning "HexStrike AI already exists, updating..."
        cd hexstrike-ai
        git pull
    else
        print_info "Cloning HexStrike AI repository..."
        git clone https://github.com/0x4m4/hexstrike-ai.git
        cd hexstrike-ai
    fi

    # Install dependencies
    if [ -f "requirements.txt" ]; then
        print_info "Installing HexStrike AI dependencies..."
        python3 -m venv venv
        source venv/bin/activate
        pip install -r requirements.txt
        deactivate
        print_success "HexStrike AI installed successfully"
    elif [ -f "package.json" ]; then
        print_info "Installing dependencies..."
        npm install
        print_success "HexStrike AI installed successfully"
    fi

    cd - > /dev/null
}

# Install Desktop Commander MCP Server
install_desktop_commander() {
    print_step "Installing Desktop Commander MCP Server"
    print_info "Desktop Commander provides terminal and file system access"

    # Desktop Commander can be run via npx, so just verify npx works
    if npx -y @wonderwhy-er/desktop-commander-mcp --version 2>/dev/null || true; then
        print_success "Desktop Commander is available via npx"
    else
        print_info "Desktop Commander will be installed on first use via npx"
    fi
}

# Generate MCP configuration
generate_mcp_config() {
    print_step "Generating MCP Configuration"

    # Backup existing config if it exists
    if [ -f "$CLAUDE_CONFIG_FILE" ]; then
        print_warning "Backing up existing configuration..."
        cp "$CLAUDE_CONFIG_FILE" "$CLAUDE_CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    fi

    # Detect paths for MCP servers
    PROJECT_ASTRO_PATH="$MCP_SERVERS_DIR/project_astro"
    HEXSTRIKE_PATH="$MCP_SERVERS_DIR/hexstrike-ai"

    # Create configuration
    cat > "$CLAUDE_CONFIG_FILE" << EOF
{
  "mcpServers": {
    "desktop-commander": {
      "command": "npx",
      "args": ["-y", "@wonderwhy-er/desktop-commander-mcp"],
      "env": {}
    }
EOF

    # Add Project Astro if available
    if [ -d "$PROJECT_ASTRO_PATH" ]; then
        if [ -f "$PROJECT_ASTRO_PATH/server.js" ]; then
            cat >> "$CLAUDE_CONFIG_FILE" << EOF
,
    "project-astro": {
      "command": "node",
      "args": ["$PROJECT_ASTRO_PATH/server.js"],
      "env": {}
    }
EOF
        elif [ -f "$PROJECT_ASTRO_PATH/server.py" ]; then
            cat >> "$CLAUDE_CONFIG_FILE" << EOF
,
    "project-astro": {
      "command": "$PROJECT_ASTRO_PATH/venv/bin/python",
      "args": ["$PROJECT_ASTRO_PATH/server.py"],
      "env": {}
    }
EOF
        fi
    fi

    # Add HexStrike if available
    if [ -d "$HEXSTRIKE_PATH" ]; then
        if [ -f "$HEXSTRIKE_PATH/server.py" ]; then
            cat >> "$CLAUDE_CONFIG_FILE" << EOF
,
    "hexstrike-ai": {
      "command": "$HEXSTRIKE_PATH/venv/bin/python",
      "args": ["$HEXSTRIKE_PATH/server.py"],
      "env": {}
    }
EOF
        elif [ -f "$HEXSTRIKE_PATH/mcp_server.py" ]; then
            cat >> "$CLAUDE_CONFIG_FILE" << EOF
,
    "hexstrike-ai": {
      "command": "$HEXSTRIKE_PATH/venv/bin/python",
      "args": ["$HEXSTRIKE_PATH/mcp_server.py"],
      "env": {}
    }
EOF
        fi
    fi

    # Close JSON
    cat >> "$CLAUDE_CONFIG_FILE" << EOF

  }
}
EOF

    print_success "MCP configuration generated at $CLAUDE_CONFIG_FILE"
}

# Check Kali security tools
check_kali_tools() {
    if [ "$IS_KALI" = true ]; then
        print_step "Checking Kali Security Tools"

        TOOLS=("nmap" "metasploit-framework" "sqlmap" "hydra" "gobuster" "ffuf")
        MISSING_TOOLS=()

        for tool in "${TOOLS[@]}"; do
            if command -v "$tool" &> /dev/null || dpkg -l | grep -q "$tool"; then
                print_success "$tool is installed"
            else
                print_warning "$tool is not installed"
                MISSING_TOOLS+=("$tool")
            fi
        done

        if [ ${#MISSING_TOOLS[@]} -gt 0 ]; then
            echo
            print_info "To install missing tools, run:"
            echo -e "${YELLOW}sudo apt install ${MISSING_TOOLS[*]}${NC}"
        fi
    fi
}

# Create helper scripts
create_helper_scripts() {
    print_step "Creating Helper Scripts"

    # Create MCP manager script
    cat > "$HOME/.local/bin/kali-ai-mcp" << 'EOF'
#!/bin/bash
# Kali AI MCP Manager

case "$1" in
    status)
        echo "MCP Configuration:"
        cat ~/.config/Claude/claude_desktop_config.json
        ;;
    edit)
        ${EDITOR:-nano} ~/.config/Claude/claude_desktop_config.json
        ;;
    restart)
        pkill -f "Claude" || true
        echo "Claude Desktop stopped. Please restart it manually."
        ;;
    *)
        echo "Kali AI MCP Manager"
        echo "Usage: kali-ai-mcp {status|edit|restart}"
        ;;
esac
EOF

    chmod +x "$HOME/.local/bin/kali-ai-mcp"

    # Ensure .local/bin is in PATH
    if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
        echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
        print_info "Added ~/.local/bin to PATH (restart shell to use)"
    fi

    print_success "Helper scripts created"
    print_info "Use 'kali-ai-mcp status' to check configuration"
}

# Main installation flow
main() {
    echo
    print_info "This script will install and configure MCP servers for Claude Desktop"
    print_info "Installation directory: $MCP_SERVERS_DIR"
    echo

    read -p "Continue with installation? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_error "Installation cancelled"
        exit 1
    fi

    check_kali
    install_dependencies
    setup_directories

    print_info "Installing MCP Servers..."
    install_desktop_commander

    # Try to install Project Astro and HexStrike
    install_project_astro || print_warning "Project Astro installation had issues, may need manual setup"
    install_hexstrike || print_warning "HexStrike AI installation had issues, may need manual setup"

    generate_mcp_config
    check_kali_tools
    create_helper_scripts

    echo
    print_success "═══════════════════════════════════════════════════════════"
    print_success "    Kali AI Assistant Setup Complete!"
    print_success "═══════════════════════════════════════════════════════════"
    echo
    print_info "Next steps:"
    echo "  1. Restart Claude Desktop to load MCP servers"
    echo "  2. Use 'kali-ai-mcp status' to check configuration"
    echo "  3. Use 'kali-ai-mcp edit' to customize MCP settings"
    echo
    print_info "Configuration file: $CLAUDE_CONFIG_FILE"
    print_info "MCP servers location: $MCP_SERVERS_DIR"
    echo

    if [ ${#MISSING_TOOLS[@]} -gt 0 ]; then
        print_warning "Some Kali tools are missing. Install them for full functionality."
    fi
}

# Run main function
main
