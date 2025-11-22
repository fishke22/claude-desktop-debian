#!/bin/bash
################################################################################
# MCP Configuration Manager for Kali AI Assistant
#
# This script helps manage MCP server configurations for Claude Desktop
################################################################################

CLAUDE_CONFIG_DIR="$HOME/.config/Claude"
CLAUDE_CONFIG_FILE="$CLAUDE_CONFIG_DIR/claude_desktop_config.json"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

print_header() {
    echo -e "${CYAN}╔═══════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║     Kali AI - MCP Configuration Manager      ║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════╝${NC}"
    echo
}

show_status() {
    print_header
    echo -e "${BLUE}Current MCP Configuration:${NC}"
    echo

    if [ ! -f "$CLAUDE_CONFIG_FILE" ]; then
        echo -e "${RED}No configuration file found${NC}"
        echo "Location: $CLAUDE_CONFIG_FILE"
        return 1
    fi

    # Pretty print JSON
    if command -v jq &> /dev/null; then
        cat "$CLAUDE_CONFIG_FILE" | jq '.'
    else
        cat "$CLAUDE_CONFIG_FILE"
    fi

    echo
    echo -e "${GREEN}Configuration file: ${NC}$CLAUDE_CONFIG_FILE"

    # Count servers
    if command -v jq &> /dev/null; then
        SERVER_COUNT=$(cat "$CLAUDE_CONFIG_FILE" | jq '.mcpServers | length')
        echo -e "${GREEN}MCP Servers configured: ${NC}$SERVER_COUNT"

        echo
        echo -e "${BLUE}Configured servers:${NC}"
        cat "$CLAUDE_CONFIG_FILE" | jq -r '.mcpServers | keys[]' | while read server; do
            echo -e "  ${GREEN}✓${NC} $server"
        done
    fi
}

list_servers() {
    echo -e "${BLUE}Available MCP Servers:${NC}\n"

    echo -e "${GREEN}1. Desktop Commander${NC}"
    echo "   Terminal and file system operations"
    echo "   Command: npx -y @wonderwhy-er/desktop-commander-mcp"
    echo

    echo -e "${GREEN}2. Project Astro${NC}"
    echo "   Kali Linux security tools (Nmap, Metasploit, SQLMap, etc.)"
    echo "   Repository: https://github.com/whit3rabbit0/project_astro"
    echo

    echo -e "${GREEN}3. HexStrike AI${NC}"
    echo "   150+ cybersecurity tools for automated pentesting"
    echo "   Repository: https://github.com/0x4m4/hexstrike-ai"
    echo

    echo -e "${GREEN}4. Filesystem MCP${NC}"
    echo "   Advanced file operations and search"
    echo "   Command: npx -y @modelcontextprotocol/server-filesystem /"
    echo

    echo -e "${GREEN}5. GitHub MCP${NC}"
    echo "   GitHub repository operations"
    echo "   Command: npx -y @modelcontextprotocol/server-github"
    echo
}

add_server() {
    echo -e "${BLUE}Add New MCP Server${NC}\n"

    echo "Select a server to add:"
    echo "1) Desktop Commander"
    echo "2) Project Astro (requires manual installation)"
    echo "3) HexStrike AI (requires manual installation)"
    echo "4) Filesystem MCP"
    echo "5) GitHub MCP"
    echo "6) Custom server"
    echo

    read -p "Choice (1-6): " choice

    case $choice in
        1)
            add_desktop_commander
            ;;
        2)
            add_project_astro
            ;;
        3)
            add_hexstrike
            ;;
        4)
            add_filesystem
            ;;
        5)
            add_github
            ;;
        6)
            add_custom
            ;;
        *)
            echo -e "${RED}Invalid choice${NC}"
            ;;
    esac
}

add_desktop_commander() {
    echo -e "${GREEN}Adding Desktop Commander...${NC}"

    # Check if config exists
    if [ ! -f "$CLAUDE_CONFIG_FILE" ]; then
        mkdir -p "$CLAUDE_CONFIG_DIR"
        echo '{"mcpServers":{}}' > "$CLAUDE_CONFIG_FILE"
    fi

    # Add using jq if available, otherwise manual
    if command -v jq &> /dev/null; then
        tmp=$(mktemp)
        jq '.mcpServers["desktop-commander"] = {"command": "npx", "args": ["-y", "@wonderwhy-er/desktop-commander-mcp"], "env": {}}' "$CLAUDE_CONFIG_FILE" > "$tmp"
        mv "$tmp" "$CLAUDE_CONFIG_FILE"
        echo -e "${GREEN}✓ Desktop Commander added${NC}"
    else
        echo -e "${YELLOW}Please install jq for automatic configuration${NC}"
        echo "Or manually add to $CLAUDE_CONFIG_FILE"
    fi
}

add_filesystem() {
    echo -e "${GREEN}Adding Filesystem MCP...${NC}"

    read -p "Enter root path (default: /): " root_path
    root_path=${root_path:-/}

    if command -v jq &> /dev/null; then
        tmp=$(mktemp)
        jq --arg path "$root_path" '.mcpServers["filesystem"] = {"command": "npx", "args": ["-y", "@modelcontextprotocol/server-filesystem", $path], "env": {}}' "$CLAUDE_CONFIG_FILE" > "$tmp"
        mv "$tmp" "$CLAUDE_CONFIG_FILE"
        echo -e "${GREEN}✓ Filesystem MCP added with root: $root_path${NC}"
    fi
}

edit_config() {
    echo -e "${BLUE}Opening configuration in editor...${NC}"

    if [ ! -f "$CLAUDE_CONFIG_FILE" ]; then
        echo -e "${RED}No configuration file found${NC}"
        return 1
    fi

    ${EDITOR:-nano} "$CLAUDE_CONFIG_FILE"

    # Validate JSON
    if command -v jq &> /dev/null; then
        if jq empty "$CLAUDE_CONFIG_FILE" 2>/dev/null; then
            echo -e "${GREEN}✓ Configuration is valid JSON${NC}"
        else
            echo -e "${RED}✗ Configuration has JSON errors${NC}"
        fi
    fi
}

backup_config() {
    if [ ! -f "$CLAUDE_CONFIG_FILE" ]; then
        echo -e "${RED}No configuration file to backup${NC}"
        return 1
    fi

    BACKUP_FILE="$CLAUDE_CONFIG_FILE.backup.$(date +%Y%m%d_%H%M%S)"
    cp "$CLAUDE_CONFIG_FILE" "$BACKUP_FILE"
    echo -e "${GREEN}✓ Backup created: $BACKUP_FILE${NC}"
}

restore_config() {
    echo -e "${BLUE}Available backups:${NC}\n"

    BACKUPS=$(ls -1t "$CLAUDE_CONFIG_DIR"/*.backup.* 2>/dev/null)

    if [ -z "$BACKUPS" ]; then
        echo -e "${YELLOW}No backups found${NC}"
        return 1
    fi

    i=1
    echo "$BACKUPS" | while read backup; do
        echo "$i) $(basename $backup)"
        i=$((i+1))
    done

    echo
    read -p "Select backup to restore (or 0 to cancel): " choice

    if [ "$choice" = "0" ]; then
        return 0
    fi

    SELECTED=$(echo "$BACKUPS" | sed -n "${choice}p")

    if [ -n "$SELECTED" ]; then
        cp "$SELECTED" "$CLAUDE_CONFIG_FILE"
        echo -e "${GREEN}✓ Configuration restored from $(basename $SELECTED)${NC}"
    fi
}

restart_claude() {
    echo -e "${BLUE}Restarting Claude Desktop...${NC}"

    # Kill Claude processes
    pkill -f "claude" || true

    echo -e "${YELLOW}Claude Desktop stopped${NC}"
    echo "Please restart Claude Desktop manually to load new configuration"
}

show_menu() {
    print_header

    echo "1) Show current configuration"
    echo "2) List available MCP servers"
    echo "3) Add MCP server"
    echo "4) Edit configuration"
    echo "5) Backup configuration"
    echo "6) Restore configuration"
    echo "7) Restart Claude Desktop"
    echo "8) Exit"
    echo

    read -p "Choose an option: " choice

    case $choice in
        1) show_status ;;
        2) list_servers ;;
        3) add_server ;;
        4) edit_config ;;
        5) backup_config ;;
        6) restore_config ;;
        7) restart_claude ;;
        8) exit 0 ;;
        *) echo -e "${RED}Invalid choice${NC}" ;;
    esac

    echo
    read -p "Press Enter to continue..."
    clear
    show_menu
}

# Main
if [ "$1" = "status" ]; then
    show_status
elif [ "$1" = "edit" ]; then
    edit_config
elif [ "$1" = "backup" ]; then
    backup_config
elif [ "$1" = "restart" ]; then
    restart_claude
else
    clear
    show_menu
fi
