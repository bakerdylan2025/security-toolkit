#!/bin/bash
# Integration Test Script
# Tests all AI platform integrations

TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_FILE="$TOOLKIT_DIR/config/bb-config.conf"

# Colors
G='\033[0;32m' Y='\033[1;33m' R='\033[0;31m' B='\033[0;34m' NC='\033[0m'

echo "╔════════════════════════════════════════════╗"
echo "║   Bug Bounty Toolkit Integration Test     ║"
echo "╚════════════════════════════════════════════╝"
echo ""

PASS=0
FAIL=0

test_pass() {
    echo -e "${G}✓${NC} $1"
    ((PASS++))
}

test_fail() {
    echo -e "${R}✗${NC} $1"
    ((FAIL++))
}

test_warn() {
    echo -e "${Y}⚠${NC} $1"
}

# Load config if exists
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
    test_pass "Configuration file loaded"
else
    test_warn "Configuration not found - run ./setup.sh first"
fi

echo ""
echo -e "${B}[*]${NC} Testing Local AI (Termux)..."

# Test Termux Claude
if command -v claude &> /dev/null; then
    if echo "respond with: OK" | timeout 10 claude 2>/dev/null | grep -qi "ok"; then
        test_pass "Termux Claude CLI working"
    else
        test_warn "Termux Claude installed but may need API key"
    fi
else
    test_fail "Termux Claude CLI not found"
    echo "    Install: npm install -g @anthropic/claude-cli"
fi

# Test Termux Gemini
if command -v gemini &> /dev/null; then
    if [ -n "$GEMINI_API_KEY" ]; then
        test_pass "Termux Gemini CLI installed and configured"
    else
        test_warn "Gemini installed but GEMINI_API_KEY not set"
    fi
else
    test_fail "Termux Gemini CLI not found"
    echo "    Install: pip install google-generativeai"
fi

echo ""
echo -e "${B}[*]${NC} Testing SSH Connection to Kali..."

if [ -n "$KALI_HOST" ]; then
    if ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -i "${KALI_KEY:-~/.ssh/id_rsa}" "${KALI_USER}@${KALI_HOST}" "echo 'SSH OK'" 2>/dev/null | grep -q "SSH OK"; then
        test_pass "Kali SSH connection successful"
        KALI_CONNECTED=true
    else
        test_fail "Cannot connect to Kali at ${KALI_USER}@${KALI_HOST}"
        echo "    Check: 1) Kali is running, 2) SSH enabled, 3) Network connection"
        KALI_CONNECTED=false
    fi
else
    test_warn "Kali host not configured - run ./setup.sh"
    KALI_CONNECTED=false
fi

if [ "$KALI_CONNECTED" = true ]; then
    echo ""
    echo -e "${B}[*]${NC} Testing Remote AI (Kali)..."

    # Test Kali Claude
    if ssh -i "${KALI_KEY:-~/.ssh/id_rsa}" "${KALI_USER}@${KALI_HOST}" "command -v claude-cli" &>/dev/null; then
        test_pass "Kali Claude CLI installed"
    else
        test_fail "Kali Claude CLI not found"
        echo "    Install on Kali: npm install -g @anthropic/claude-cli"
    fi

    # Test Kali Gemini
    if ssh -i "${KALI_KEY:-~/.ssh/id_rsa}" "${KALI_USER}@${KALI_HOST}" "command -v gemini-cli" &>/dev/null; then
        test_pass "Kali Gemini CLI installed"
    else
        test_fail "Kali Gemini CLI not found"
        echo "    Install on Kali: pip install google-generativeai"
    fi

    echo ""
    echo -e "${B}[*]${NC} Testing Kali Security Tools..."

    # Test common tools
    TOOLS=("nmap" "nuclei" "subfinder" "httpx" "sqlmap")
    FOUND_TOOLS=0

    for tool in "${TOOLS[@]}"; do
        if ssh -i "${KALI_KEY:-~/.ssh/id_rsa}" "${KALI_USER}@${KALI_HOST}" "command -v $tool" &>/dev/null; then
            ((FOUND_TOOLS++))
        fi
    done

    if [ $FOUND_TOOLS -ge 3 ]; then
        test_pass "Kali tools available ($FOUND_TOOLS/5 tested)"
    else
        test_warn "Limited Kali tools found ($FOUND_TOOLS/5)"
    fi
fi

echo ""
echo -e "${B}[*]${NC} Testing Toolkit Scripts..."

# Check if scripts are executable
if [ -x "$TOOLKIT_DIR/bb-hunt" ]; then
    test_pass "bb-hunt script is executable"
else
    test_fail "bb-hunt script not executable"
    echo "    Fix: chmod +x bb-hunt"
fi

# Count automation scripts
SCRIPT_COUNT=$(find "$TOOLKIT_DIR/automation/scripts" -type f -name "*.sh" 2>/dev/null | wc -l)
if [ $SCRIPT_COUNT -gt 0 ]; then
    test_pass "Automation scripts present ($SCRIPT_COUNT found)"
else
    test_warn "No automation scripts found"
fi

echo ""
echo -e "${B}[*]${NC} Testing Directory Structure..."

REQUIRED_DIRS=("hunts" "reports" "tools" "ai-integration" "automation")
MISSING_DIRS=()

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$TOOLKIT_DIR/$dir" ]; then
        ((PASS++))
    else
        MISSING_DIRS+=("$dir")
        ((FAIL++))
    fi
done

if [ ${#MISSING_DIRS[@]} -eq 0 ]; then
    test_pass "All required directories present"
else
    test_fail "Missing directories: ${MISSING_DIRS[*]}"
fi

# Check templates
if [ -f "$TOOLKIT_DIR/reports/templates/hackerone-template.md" ]; then
    test_pass "Report templates installed"
else
    test_fail "Report templates missing"
fi

echo ""
echo "╔════════════════════════════════════════════╗"
echo "║           Test Results                     ║"
echo "╚════════════════════════════════════════════╝"
echo ""
echo -e "Passed: ${G}$PASS${NC}"
echo -e "Failed: ${R}$FAIL${NC}"
echo ""

# Determine AI team capability
if command -v claude &>/dev/null && command -v gemini &>/dev/null && [ "$KALI_CONNECTED" = true ]; then
    echo -e "${G}🎯 AI Team Mode: FULL${NC}"
    echo "All platforms available - maximum power!"
elif command -v claude &>/dev/null && command -v gemini &>/dev/null; then
    echo -e "${Y}🎯 AI Team Mode: LOCAL${NC}"
    echo "Termux AIs available - good for mobile hunting"
elif [ "$KALI_CONNECTED" = true ]; then
    echo -e "${Y}🎯 AI Team Mode: REMOTE${NC}"
    echo "Kali connection available"
elif command -v claude &>/dev/null; then
    echo -e "${Y}🎯 AI Team Mode: LITE${NC}"
    echo "Claude only - basic functionality"
else
    echo -e "${R}⚠️  AI Team Mode: NONE${NC}"
    echo "Install claude-cli or gemini-cli to enable AI features"
fi

echo ""

if [ $FAIL -eq 0 ]; then
    echo -e "${G}✓ All tests passed! Ready to hunt!${NC}"
    echo ""
    echo "Next steps:"
    echo "  ./bb-hunt hunt target.com"
    exit 0
else
    echo -e "${Y}⚠ Some tests failed - see details above${NC}"
    echo ""
    echo "Recommended fixes:"

    if ! command -v claude &>/dev/null; then
        echo "  • Install Claude CLI: npm install -g @anthropic/claude-cli"
    fi

    if ! command -v gemini &>/dev/null; then
        echo "  • Install Gemini CLI: pip install google-generativeai"
    fi

    if [ "$KALI_CONNECTED" != true ]; then
        echo "  • Configure Kali: ./setup.sh"
        echo "  • Check Kali SSH: ssh ${KALI_USER}@${KALI_HOST}"
    fi

    echo ""
    echo "You can still use the toolkit with limited functionality"
    exit 1
fi
