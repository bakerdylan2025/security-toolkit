#!/bin/bash
################################################################################
# BB HUNT MASTER - Ultimate Bug Bounty Automation
# Combines: BugBountyScanner + awesome-tools + AI + existing automation
################################################################################

set -e

G='\033[0;32m' Y='\033[1;33m' R='\033[0;31m' B='\033[0;34m'
C='\033[0;36m' M='\033[0;35m' NC='\033[0m' W='\033[1;37m'

log()   { echo -e "${G}[✓]${NC} $1"; }
info()  { echo -e "${B}[*]${NC} $1"; }
warn()  { echo -e "${Y}[!]${NC} $1"; }
error() { echo -e "${R}[✗]${NC} $1"; exit 1; }
ai()    { echo -e "${C}[AI]${NC} $1"; }
bot()   { echo -e "${W}[BOT]${NC} $1"; }

banner() {
    clear
    cat << "EOF"
╔══════════════════════════════════════════════════════════════════╗
║                  BB HUNT MASTER v2.0                             ║
║            Full-Stack Bug Bounty Automation                      ║
║                                                                  ║
║  Features: Recon → Scan → AI Analysis → Exploit → Report        ║
╚══════════════════════════════════════════════════════════════════╝
EOF
    echo ""
}

show_help() {
    banner
    cat << EOF
${C}QUICK START:${NC}
    ${G}./BB_HUNT_MASTER.sh target.com${NC}                 # Basic scan
    ${G}./BB_HUNT_MASTER.sh target.com --quick${NC}         # Fast scan
    ${G}./BB_HUNT_MASTER.sh target.com --full${NC}          # Deep scan + AI
    ${G}./BB_HUNT_MASTER.sh --auto${NC}                     # Auto-hunt mode

${C}MODES:${NC}
    ${G}--quick${NC}         Fast reconnaissance only (15-30 min)
    ${G}--full${NC}          Deep scan with AI analysis (1-4 hours)
    ${G}--auto${NC}          Continuous hunting (24/7)
    ${G}--exploit${NC}       Enable auto-exploitation
    ${G}--stealth${NC}       Slow, stealthy scanning

${C}PLATFORMS:${NC}
    ${G}--hackerone${NC}     HackerOne target
    ${G}--bugcrowd${NC}      Bugcrowd target
    ${G}--intigriti${NC}     Intigriti target

${C}AI FEATURES:${NC}
    ${G}--ai${NC}            Enable AI analysis (Gemini + Claude)
    ${G}--no-ai${NC}         Disable AI features
    ${G}--kali${NC}          Offload heavy scans to Kali laptop

${C}EXAMPLES:${NC}
    # Quick recon on HackerOne target
    ./BB_HUNT_MASTER.sh hackerone.com --quick --hackerone

    # Full automated hunt with AI
    ./BB_HUNT_MASTER.sh example.com --full --ai --exploit

    # Continuous hunting bot
    ./BB_HUNT_MASTER.sh --auto --stealth

${C}WORKFLOW:${NC}
    1. ${B}Subdomain Discovery${NC}  (Amass, Subfinder, AssetFinder)
    2. ${B}Port Scanning${NC}        (Nmap, RustScan, Naabu)
    3. ${B}Tech Detection${NC}       (Httpx, Wappalyzer)
    4. ${B}Content Discovery${NC}    (Ffuf, Gobuster, Feroxbuster)
    5. ${B}Screenshots${NC}          (Gowitness, Aquatone)
    6. ${B}Vulnerability Scan${NC}   (Nuclei, XSStrike, SQLMap)
    7. ${B}AI Analysis${NC}          (Gemini validates findings)
    8. ${B}POC Generation${NC}       (Auto-create exploits)
    9. ${B}Report Creation${NC}      (Platform-specific templates)

${C}OUTPUT:${NC}
    Results: ~/bb-results/[domain]/
    Reports: ~/REPORTS_TO_SUBMIT/

EOF
}

# Default settings
TARGET=""
MODE="normal"
PLATFORM=""
AI_ENABLED=true
STEALTH=false
USE_KALI=false
AUTO_MODE=false
EXPLOIT_MODE=false

# Directories
BASE_DIR="$HOME"
RESULTS_DIR="$BASE_DIR/bb-results"
REPORTS_DIR="$BASE_DIR/REPORTS_TO_SUBMIT"
BBS_DIR="$BASE_DIR/BugBountyScanner"
TOOLKIT_DIR="$BASE_DIR/bugbounty-toolkit"

# Parse arguments
if [ $# -eq 0 ]; then
    show_help
    exit 0
fi

# First arg is target if it doesn't start with --
if [[ ! "$1" =~ ^-- ]]; then
    TARGET="$1"
    shift
fi

while [[ $# -gt 0 ]]; do
    case $1 in
        --quick)        MODE="quick"; shift ;;
        --full)         MODE="full"; shift ;;
        --auto)         AUTO_MODE=true; shift ;;
        --exploit)      EXPLOIT_MODE=true; shift ;;
        --stealth)      STEALTH=true; shift ;;
        --ai)           AI_ENABLED=true; shift ;;
        --no-ai)        AI_ENABLED=false; shift ;;
        --kali)         USE_KALI=true; shift ;;
        --hackerone)    PLATFORM="hackerone"; shift ;;
        --bugcrowd)     PLATFORM="bugcrowd"; shift ;;
        --intigriti)    PLATFORM="intigriti"; shift ;;
        -h|--help)      show_help; exit 0 ;;
        *)              shift ;;
    esac
done

################################################################################
# MAIN WORKFLOW
################################################################################

run_hunt() {
    local target=$1
    local mode=$2

    banner
    bot "Starting hunt on: ${C}$target${NC}"
    bot "Mode: ${C}$mode${NC} | AI: ${C}$AI_ENABLED${NC} | Platform: ${C}${PLATFORM:-auto}${NC}"
    echo ""

    # Create workspace
    local workspace="$RESULTS_DIR/$target"
    mkdir -p "$workspace"
    cd "$workspace"

    log "Workspace: $workspace"
    echo ""

    # PHASE 1: RECON
    bot "PHASE 1: Reconnaissance"

    if [ "$mode" = "quick" ]; then
        info "Quick mode - basic recon only"
        run_quick_recon "$target"
    else
        info "Full mode - comprehensive recon"
        run_full_recon "$target"
    fi

    # PHASE 2: VULNERABILITY SCANNING
    if [ "$mode" != "quick" ]; then
        echo ""
        bot "PHASE 2: Vulnerability Scanning"
        run_vulnerability_scan "$target"
    fi

    # PHASE 3: AI ANALYSIS
    if [ "$AI_ENABLED" = true ] && [ "$mode" = "full" ]; then
        echo ""
        bot "PHASE 3: AI Analysis"
        run_ai_analysis "$target"
    fi

    # PHASE 4: EXPLOITATION
    if [ "$EXPLOIT_MODE" = true ]; then
        echo ""
        bot "PHASE 4: Exploitation & POC Generation"
        run_exploitation "$target"
    fi

    # PHASE 5: REPORTING
    echo ""
    bot "PHASE 5: Report Generation"
    generate_report "$target"

    echo ""
    log "${G}╔════════════════════════════════════════════════╗${NC}"
    log "${G}║           HUNT COMPLETE!                      ║${NC}"
    log "${G}╚════════════════════════════════════════════════╝${NC}"
    echo ""
    info "Results: $workspace"
    info "Report: $REPORTS_DIR/${target}_report.md"
}

run_quick_recon() {
    local target=$1

    info "Enumerating subdomains..."
    if command -v subfinder &>/dev/null; then
        subfinder -d "$target" -silent -o subdomains.txt
    else
        # Fallback to basic DNS
        echo "$target" > subdomains.txt
        echo "www.$target" >> subdomains.txt
    fi

    info "Probing live hosts..."
    if command -v httpx &>/dev/null && [ -f subdomains.txt ]; then
        cat subdomains.txt | httpx -silent -o live_hosts.txt
    else
        cp subdomains.txt live_hosts.txt
    fi

    local sub_count=$(wc -l < subdomains.txt 2>/dev/null || echo 0)
    local live_count=$(wc -l < live_hosts.txt 2>/dev/null || echo 0)

    log "Subdomains: $sub_count | Live hosts: $live_count"
}

run_full_recon() {
    local target=$1

    # Use BugBountyScanner if available
    if [ -f "$BBS_DIR/BugBountyScanner.sh" ]; then
        info "Running BugBountyScanner..."
        cd "$RESULTS_DIR"
        bash "$BBS_DIR/BugBountyScanner.sh" -d "$target" --quick -o "$RESULTS_DIR" 2>&1 | grep -v "^\[" || true
        cd "$RESULTS_DIR/$target" || return
    else
        # Manual recon
        run_quick_recon "$target"
    fi

    # Enhanced enumeration
    if [ -f "$TOOLKIT_DIR/tools/recon-helper.py" ]; then
        info "Running enhanced recon..."
        python3 "$TOOLKIT_DIR/tools/recon-helper.py" subdomain "$target" >> subdomains.txt 2>/dev/null || true
        sort -u subdomains.txt -o subdomains.txt
    fi

    # Port scanning
    if [ "$USE_KALI" = true ]; then
        info "Offloading port scan to Kali..."
        # Copy subdomain list and scan remotely
        scp subdomains.txt dylanslaptop@100.109.124.84:/tmp/targets.txt &>/dev/null || true
        ssh dylanslaptop@100.109.124.84 "nmap -iL /tmp/targets.txt -p- --open -oN /tmp/ports.txt" &>/dev/null || true
        scp dylanslaptop@100.109.124.84:/tmp/ports.txt ports.txt &>/dev/null || true
    fi

    log "Full reconnaissance complete"
}

run_vulnerability_scan() {
    local target=$1

    mkdir -p scans
    cd scans

    # Use existing bb-auto-hunter
    if [ -f "$BASE_DIR/bb-auto-hunter.sh" ]; then
        info "Running automated vulnerability scanner..."

        local speed_arg="medium"
        [ "$STEALTH" = true ] && speed_arg="slow"

        bash "$BASE_DIR/bb-auto-hunter.sh" \
            --target "$target" \
            --mode auto \
            --speed "$speed_arg" \
            --tests xss,idor,sqli,auth \
            2>&1 | tail -20
    fi

    # Nuclei scan
    if command -v nuclei &>/dev/null && [ -f "../live_hosts.txt" ]; then
        info "Running Nuclei scanner..."
        cat ../live_hosts.txt | nuclei -silent -severity critical,high -o nuclei_findings.txt 2>/dev/null || true
    fi

    cd ..
    log "Vulnerability scanning complete"
}

run_ai_analysis() {
    local target=$1

    local gemini_cli="$TOOLKIT_DIR/tools/gemini-cli.sh"

    if [ ! -x "$gemini_cli" ]; then
        warn "Gemini CLI not found, skipping AI analysis"
        return
    fi

    mkdir -p ai-analysis

    ai "Analyzing findings with Gemini AI..."

    # Analyze all findings
    find scans -name "*findings*.txt" -o -name "*candidates*.txt" | while read file; do
        if [ -s "$file" ]; then
            local basename=$(basename "$file")
            ai "Processing $basename..."

            cat "$file" | "$gemini_cli" "You are a bug bounty expert. Analyze these potential vulnerabilities. For each: 1) Confirm if real 2) Rate severity 3) Estimate bounty value 4) Suggest next steps. Be concise." > "ai-analysis/${basename}.analysis" 2>/dev/null || true
        fi
    done

    log "AI analysis complete"
}

run_exploitation() {
    local target=$1

    mkdir -p exploits

    if [ -f "$BASE_DIR/bb-validator.sh" ]; then
        info "Generating POC templates..."
        bash "$BASE_DIR/bb-validator.sh" all --target "$target" --output exploits/poc_guide.txt 2>/dev/null || true
    fi

    log "Exploitation phase complete"
}

generate_report() {
    local target=$1

    local report_file="$REPORTS_DIR/${target}_report_$(date +%Y%m%d).md"

    cat > "$report_file" << EOF
# Bug Bounty Report: $target
**Date:** $(date)
**Platform:** ${PLATFORM:-Unknown}
**Hunter:** BB Hunt Master v2.0

## Summary

Target: $target
Mode: $MODE
Duration: N/A

## Reconnaissance

$([ -f subdomains.txt ] && echo "- Subdomains found: $(wc -l < subdomains.txt)")
$([ -f live_hosts.txt ] && echo "- Live hosts: $(wc -l < live_hosts.txt)")
$([ -f ports.txt ] && echo "- Port scan: Complete")

## Vulnerabilities

$(find scans -name "*findings*.txt" 2>/dev/null | while read f; do
    if [ -s "$f" ]; then
        echo "### $(basename $f)"
        echo '```'
        head -20 "$f"
        echo '```'
        echo ""
    fi
done)

## AI Analysis

$(find ai-analysis -name "*.analysis" 2>/dev/null | while read f; do
    if [ -s "$f" ]; then
        echo "### $(basename $f)"
        cat "$f"
        echo ""
    fi
done)

## POCs

$([ -f exploits/poc_guide.txt ] && cat exploits/poc_guide.txt | head -50)

## Impact

[TODO: Add impact assessment]

## Remediation

[TODO: Add remediation steps]

---
*Generated by BB Hunt Master v2.0*
*$(date)*
EOF

    log "Report generated: $report_file"
}

################################################################################
# EXECUTION
################################################################################

if [ "$AUTO_MODE" = true ]; then
    bot "AUTO MODE - Continuous hunting"
    echo ""

    # Auto-select targets from platforms
    TARGETS=("hackerone.com" "bugcrowd.com" "example.com")

    for target in "${TARGETS[@]}"; do
        run_hunt "$target" "full"
        echo ""
        info "Sleeping 30 seconds before next target..."
        sleep 30
    done

elif [ -z "$TARGET" ]; then
    error "No target specified. Use: ./BB_HUNT_MASTER.sh target.com"
else
    run_hunt "$TARGET" "$MODE"
fi
