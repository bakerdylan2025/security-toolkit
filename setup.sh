#!/bin/bash
# Bug Bounty Toolkit Setup

set -e

TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$TOOLKIT_DIR/config"
CONFIG_FILE="$CONFIG_DIR/bb-config.conf"

# Colors
G='\033[0;32m' Y='\033[1;33m' R='\033[0;31m' B='\033[0;34m' NC='\033[0m'

log()   { echo -e "${G}[+]${NC} $1"; }
info()  { echo -e "${B}[*]${NC} $1"; }
warn()  { echo -e "${Y}[!]${NC} $1"; }
error() { echo -e "${R}[-]${NC} $1"; }

banner() {
    cat << "EOF"
╔════════════════════════════════════════════╗
║   Bug Bounty Toolkit Setup                ║
╚════════════════════════════════════════════╝
EOF
}

banner

log "Starting setup..."

# Create config directory
mkdir -p "$CONFIG_DIR"

# Check for required tools in Termux
info "Checking Termux environment..."

MISSING_TOOLS=()

command -v curl >/dev/null || MISSING_TOOLS+=("curl")
command -v git >/dev/null || MISSING_TOOLS+=("git")
command -v ssh >/dev/null || MISSING_TOOLS+=("openssh")

if [ ${#MISSING_TOOLS[@]} -gt 0 ]; then
    warn "Missing tools: ${MISSING_TOOLS[*]}"
    read -p "Install missing tools? (y/n): " INSTALL
    if [ "$INSTALL" = "y" ]; then
        pkg install -y "${MISSING_TOOLS[@]}"
    fi
fi

# Check for AI CLI tools
info "Checking AI CLI tools..."

if command -v claude >/dev/null; then
    log "✓ Claude CLI found"
    CLAUDE_LOCAL=true
else
    warn "✗ Claude CLI not found in Termux"
    CLAUDE_LOCAL=false
fi

if command -v gemini >/dev/null; then
    log "✓ Gemini CLI found"
    GEMINI_LOCAL=true
else
    warn "✗ Gemini CLI not found in Termux"
    GEMINI_LOCAL=false
fi

# Kali connection setup
info "Setting up Kali Linux connection..."

read -p "Kali hostname/IP [kali.local]: " KALI_HOST
KALI_HOST=${KALI_HOST:-kali.local}

read -p "Kali username [kali]: " KALI_USER
KALI_USER=${KALI_USER:-kali}

read -p "SSH key path [~/.ssh/id_rsa]: " KALI_KEY
KALI_KEY=${KALI_KEY:-~/.ssh/id_rsa}

# Test Kali connection
if ssh -i "$KALI_KEY" -o ConnectTimeout=5 "$KALI_USER@$KALI_HOST" "echo 'Connection successful'" 2>/dev/null; then
    log "✓ Kali connection successful"
    KALI_CONNECTED=true

    # Check for AI tools on Kali
    if ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "command -v claude-cli" >/dev/null 2>&1; then
        log "✓ Claude CLI found on Kali"
        KALI_CLAUDE=true
    else
        warn "✗ Claude CLI not found on Kali"
        KALI_CLAUDE=false
    fi

    if ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "command -v gemini-cli" >/dev/null 2>&1; then
        log "✓ Gemini CLI found on Kali"
        KALI_GEMINI=true
    else
        warn "✗ Gemini CLI not found on Kali"
        KALI_GEMINI=false
    fi
else
    warn "✗ Cannot connect to Kali - check credentials and network"
    KALI_CONNECTED=false
    KALI_CLAUDE=false
    KALI_GEMINI=false
fi

# Determine best AI team mode
if $CLAUDE_LOCAL && $GEMINI_LOCAL && $KALI_CLAUDE && $KALI_GEMINI; then
    DEFAULT_MODE="full"
    info "All AI platforms available - Full power mode enabled!"
elif $CLAUDE_LOCAL && $GEMINI_LOCAL; then
    DEFAULT_MODE="local"
    info "Local AI platforms available"
elif $KALI_CLAUDE && $KALI_GEMINI; then
    DEFAULT_MODE="remote"
    info "Remote (Kali) AI platforms available"
elif $CLAUDE_LOCAL; then
    DEFAULT_MODE="lite"
    info "Claude only available - Lite mode"
else
    DEFAULT_MODE="lite"
    warn "Limited AI availability - Install claude-cli or gemini-cli for best results"
fi

# Platform preferences
info "Bug bounty platform preferences..."
read -p "Primary platform (hackerone/bugcrowd/immunefi) [hackerone]: " PRIMARY_PLATFORM
PRIMARY_PLATFORM=${PRIMARY_PLATFORM:-hackerone}

# Generate configuration file
log "Generating configuration..."

cat > "$CONFIG_FILE" << EOF
# Bug Bounty Toolkit Configuration
# Generated: $(date)

# Kali Connection
KALI_HOST="$KALI_HOST"
KALI_USER="$KALI_USER"
KALI_KEY="$KALI_KEY"

# AI Team Configuration
AI_TEAM_MODE="$DEFAULT_MODE"
CLAUDE_LOCAL=$CLAUDE_LOCAL
GEMINI_LOCAL=$GEMINI_LOCAL
KALI_CLAUDE=$KALI_CLAUDE
KALI_GEMINI=$KALI_GEMINI

# Platform Settings
PRIMARY_PLATFORM="$PRIMARY_PLATFORM"

# Token Optimization
TOKEN_OPTIMIZATION=true
PREFER_CHEAP_AI_FOR_SIMPLE_TASKS=true

# Automation Settings
AUTO_EVIDENCE_COLLECTION=true
AUTO_POC_VALIDATION=true
AUTO_REPORT_GENERATION=true

# Paths
TOOLKIT_DIR="$TOOLKIT_DIR"
WORDLIST_DIR="$TOOLKIT_DIR/tools/wordlists"
EVIDENCE_DIR="$TOOLKIT_DIR/evidence"

# Tool Settings
NUCLEI_TEMPLATES="/path/to/nuclei-templates"  # Update this
BURP_PROJECT_DIR="$TOOLKIT_DIR/burp-projects"

# Notifications (optional)
DISCORD_WEBHOOK=""  # Add your webhook for notifications
SLACK_WEBHOOK=""

# Git Repository (for syncing findings)
GIT_REMOTE=""  # Your GitHub repo URL
AUTO_COMMIT=false
EOF

log "Configuration saved to: $CONFIG_FILE"

# Make scripts executable
info "Setting permissions..."
find "$TOOLKIT_DIR/automation/scripts" -type f -name "*.sh" -exec chmod +x {} \;
chmod +x "$TOOLKIT_DIR/bb-hunt"

# Create directory structure if missing
info "Verifying directory structure..."
mkdir -p "$TOOLKIT_DIR"/{hunts,tools/wordlists,tools/payloads,evidence,notes/methodologies}

# Download essential wordlists (optional)
read -p "Download essential wordlists? (500MB+) (y/n): " DL_WORDLISTS
if [ "$DL_WORDLISTS" = "y" ]; then
    info "Downloading wordlists..."
    cd "$TOOLKIT_DIR/tools/wordlists"

    # SecLists (essential for bug bounty)
    if [ ! -d "SecLists" ]; then
        git clone --depth 1 https://github.com/danielmiessler/SecLists.git
    fi
fi

# Setup complete
echo ""
log "╔════════════════════════════════════════════╗"
log "║   Setup Complete!                          ║"
log "╚════════════════════════════════════════════╝"
echo ""

info "Configuration:"
echo "  - AI Team Mode: ${Y}$DEFAULT_MODE${NC}"
echo "  - Primary Platform: ${Y}$PRIMARY_PLATFORM${NC}"
echo "  - Toolkit Dir: ${B}$TOOLKIT_DIR${NC}"
echo ""

info "Quick Start:"
echo "  1. ${G}./bb-hunt hunt target.com${NC}"
echo "  2. Review report in ${B}hunts/target_*/reports/${NC}"
echo "  3. Submit to $PRIMARY_PLATFORM"
echo ""

info "Tools installed successfully!"
echo "  Run: ${G}./bb-hunt help${NC} for full usage"
echo ""

# Add to PATH suggestion
if ! echo "$PATH" | grep -q "$TOOLKIT_DIR"; then
    info "Optional: Add to PATH"
    echo "  echo 'export PATH=\"$TOOLKIT_DIR:\$PATH\"' >> ~/.bashrc"
    echo "  Then run: ${G}bb-hunt${NC} from anywhere"
fi

log "Setup complete! Happy hunting! 🎯"
