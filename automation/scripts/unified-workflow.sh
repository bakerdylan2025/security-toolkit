#!/bin/bash
# Unified Bug Bounty Workflow
# Integrates: Kali tools, Termux Claude, Termux Gemini, Claude Web

# Configuration
KALI_HOST="${KALI_HOST:-kali.local}"
KALI_USER="${KALI_USER:-kali}"
KALI_KEY="${KALI_KEY:-~/.ssh/id_rsa}"
TOOLKIT_DIR="$HOME/bugbounty-toolkit"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
NC='\033[0m'

show_usage() {
    cat << EOF
${GREEN}Bug Bounty Unified Workflow${NC}

Usage: $0 <workflow> <target> [options]

Workflows:
  ${YELLOW}full-recon${NC}       - Complete reconnaissance (Kali tools + AI analysis)
  ${YELLOW}vuln-scan${NC}        - Vulnerability scanning with AI validation
  ${YELLOW}exploit-dev${NC}      - Exploitation with AI assistance
  ${YELLOW}report-gen${NC}       - Generate platform-ready report
  ${YELLOW}poc-validate${NC}     - Validate POC with AI review

AI Platforms:
  --local-claude    Use Termux Claude (default)
  --local-gemini    Use Termux Gemini
  --kali-claude     Use Kali Claude CLI
  --kali-gemini     Use Kali Gemini CLI
  --web-prep        Prepare package for Claude Web analysis
  --all-ai          Use all AI platforms for comprehensive analysis

Examples:
  $0 full-recon target.com --local-claude --kali-gemini
  $0 vuln-scan https://target.com/api --all-ai
  $0 report-gen finding.txt --web-prep

EOF
}

# Parse arguments
WORKFLOW=$1
TARGET=$2
shift 2

USE_LOCAL_CLAUDE=false
USE_LOCAL_GEMINI=false
USE_KALI_CLAUDE=false
USE_KALI_GEMINI=false
PREP_WEB=false

# Parse flags
while [[ $# -gt 0 ]]; do
    case $1 in
        --local-claude) USE_LOCAL_CLAUDE=true ;;
        --local-gemini) USE_LOCAL_GEMINI=true ;;
        --kali-claude) USE_KALI_CLAUDE=true ;;
        --kali-gemini) USE_KALI_GEMINI=true ;;
        --web-prep) PREP_WEB=true ;;
        --all-ai)
            USE_LOCAL_CLAUDE=true
            USE_LOCAL_GEMINI=true
            USE_KALI_CLAUDE=true
            USE_KALI_GEMINI=true
            PREP_WEB=true
            ;;
    esac
    shift
done

# Default to local Claude if nothing specified
if ! $USE_LOCAL_CLAUDE && ! $USE_LOCAL_GEMINI && ! $USE_KALI_CLAUDE && ! $USE_KALI_GEMINI; then
    USE_LOCAL_CLAUDE=true
fi

TIMESTAMP=$(date +%Y%m%d_%H%M%S)
WORK_DIR="$TOOLKIT_DIR/targets/active/${TARGET//[\/:]/_}_${TIMESTAMP}"
mkdir -p "$WORK_DIR"/{recon,scans,ai-analysis,evidence,reports}

log() {
    echo -e "${GREEN}[+]${NC} $1"
}

info() {
    echo -e "${BLUE}[*]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[!]${NC} $1"
}

error() {
    echo -e "${RED}[-]${NC} $1"
}

# AI Analysis Functions
analyze_local_claude() {
    local input_file=$1
    local prompt=$2
    local output_file=$3

    info "Analyzing with Termux Claude..."
    if command -v claude &> /dev/null; then
        cat "$input_file" | claude "$prompt" > "$output_file"
        log "Local Claude analysis complete"
    else
        warn "Claude CLI not found in Termux, skipping"
    fi
}

analyze_local_gemini() {
    local input_file=$1
    local prompt=$2
    local output_file=$3

    info "Analyzing with Termux Gemini..."
    if command -v gemini &> /dev/null; then
        cat "$input_file" | gemini "$prompt" > "$output_file"
        log "Local Gemini analysis complete"
    else
        warn "Gemini CLI not found in Termux, skipping"
    fi
}

analyze_kali_ai() {
    local ai_tool=$1
    local input_file=$2
    local prompt=$3
    local output_file=$4

    info "Analyzing with Kali $ai_tool..."
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "$ai_tool '$prompt'" < "$input_file" > "$output_file"
    log "Kali $ai_tool analysis complete"
}

prepare_for_web() {
    local work_dir=$1

    info "Preparing package for Claude Web..."

    WEB_PACKAGE="$work_dir/claude-web-package"
    mkdir -p "$WEB_PACKAGE"

    # Create summary document
    cat > "$WEB_PACKAGE/ANALYSIS_SUMMARY.md" << EOF
# Bug Bounty Analysis Package
**Target:** $TARGET
**Generated:** $(date)
**Workflow:** $WORKFLOW

## Contents
1. Raw scan results → /raw-data/
2. AI analyses → /ai-analysis/
3. Evidence → /evidence/
4. Recommended actions → See sections below

## Instructions for Claude Web
Please review all files and provide:
1. Comprehensive vulnerability assessment
2. Exploitation strategy
3. Draft bug bounty report (HackerOne/Bugcrowd/Immunefi format)
4. POC validation and improvement suggestions

---

EOF

    # Copy all relevant files
    cp -r "$work_dir/scans" "$WEB_PACKAGE/raw-data"
    cp -r "$work_dir/ai-analysis" "$WEB_PACKAGE/"
    cp -r "$work_dir/evidence" "$WEB_PACKAGE/" 2>/dev/null || true

    # Create upload instructions
    cat > "$WEB_PACKAGE/UPLOAD_INSTRUCTIONS.txt" << EOF
Upload to Claude Web:
1. Create new Project or conversation
2. Upload entire claude-web-package folder
3. Paste the prompt from CLAUDE_WEB_PROMPT.txt
4. Review generated report and POC
5. Save output to reports/ directory
EOF

    log "Web package ready: $WEB_PACKAGE"
    info "Upload this folder to Claude Web for advanced analysis"
}

# Workflow Implementations
workflow_full_recon() {
    log "Starting Full Reconnaissance on $TARGET"

    # Run reconnaissance tools on Kali
    info "Running subfinder..."
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "subfinder -d $TARGET -silent" > "$WORK_DIR/recon/subdomains.txt"

    info "Probing with httpx..."
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "cat" < "$WORK_DIR/recon/subdomains.txt" | \
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "httpx -silent -status-code -title -tech-detect" > "$WORK_DIR/recon/live-hosts.txt"

    info "Running nuclei templates..."
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "cat" < "$WORK_DIR/recon/live-hosts.txt" | \
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "nuclei -silent" > "$WORK_DIR/scans/nuclei-results.txt"

    # AI Analysis
    PROMPT="Analyze these reconnaissance results. Identify: 1) High-value targets, 2) Interesting subdomains/endpoints, 3) Technology vulnerabilities, 4) Recommended testing priorities. Format as actionable checklist."

    $USE_LOCAL_CLAUDE && analyze_local_claude "$WORK_DIR/recon/live-hosts.txt" "$PROMPT" "$WORK_DIR/ai-analysis/claude-recon.md"
    $USE_LOCAL_GEMINI && analyze_local_gemini "$WORK_DIR/recon/live-hosts.txt" "$PROMPT" "$WORK_DIR/ai-analysis/gemini-recon.md"
    $USE_KALI_CLAUDE && analyze_kali_ai "claude-cli" "$WORK_DIR/recon/live-hosts.txt" "$PROMPT" "$WORK_DIR/ai-analysis/kali-claude-recon.md"
    $USE_KALI_GEMINI && analyze_kali_ai "gemini-cli" "$WORK_DIR/recon/live-hosts.txt" "$PROMPT" "$WORK_DIR/ai-analysis/kali-gemini-recon.md"

    $PREP_WEB && prepare_for_web "$WORK_DIR"

    log "Full reconnaissance complete!"
    info "Results in: $WORK_DIR"
}

workflow_report_gen() {
    log "Generating Bug Bounty Report for: $TARGET"

    if [ ! -f "$TARGET" ]; then
        error "Finding file not found: $TARGET"
        exit 1
    fi

    PROMPT="Generate a professional bug bounty report from these findings. Include: 1) Executive Summary, 2) Vulnerability Details, 3) Reproduction Steps, 4) Impact Analysis, 5) Remediation. Format for HackerOne/Bugcrowd/Immunefi submission with proper severity rating."

    $USE_LOCAL_CLAUDE && analyze_local_claude "$TARGET" "$PROMPT" "$WORK_DIR/reports/claude-report.md"
    $USE_LOCAL_GEMINI && analyze_local_gemini "$TARGET" "$PROMPT" "$WORK_DIR/reports/gemini-report.md"
    $USE_KALI_CLAUDE && analyze_kali_ai "claude-cli" "$TARGET" "$PROMPT" "$WORK_DIR/reports/kali-claude-report.md"
    $USE_KALI_GEMINI && analyze_kali_ai "gemini-cli" "$TARGET" "$PROMPT" "$WORK_DIR/reports/kali-gemini-report.md"

    $PREP_WEB && prepare_for_web "$WORK_DIR"

    log "Reports generated in: $WORK_DIR/reports"
}

# Main workflow dispatcher
case $WORKFLOW in
    full-recon) workflow_full_recon ;;
    report-gen) workflow_report_gen ;;
    *)
        error "Unknown workflow: $WORKFLOW"
        show_usage
        exit 1
        ;;
esac
