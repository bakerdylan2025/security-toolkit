#!/bin/bash
# AI Analysis Integration Script
# Sends scan results to Claude/Gemini CLI on Kali for analysis

# Configuration
KALI_HOST="${KALI_HOST:-kali.local}"
KALI_USER="${KALI_USER:-kali}"
KALI_KEY="${KALI_KEY:-~/.ssh/id_rsa}"
AI_TOOL="${AI_TOOL:-claude-cli}"  # or gemini-cli

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

show_usage() {
    echo "Usage: $0 <scan_file> [analysis_type] [ai_tool]"
    echo ""
    echo "Analysis types:"
    echo "  vuln          - Vulnerability identification (default)"
    echo "  report        - Generate bug bounty report"
    echo "  exploit       - Exploitation suggestions"
    echo "  recon         - Reconnaissance insights"
    echo "  validate      - Validate findings"
    echo ""
    echo "AI tools:"
    echo "  claude        - Use Claude CLI (default)"
    echo "  gemini        - Use Gemini CLI"
    echo "  both          - Use both for comparison"
    echo ""
    echo "Example:"
    echo "  $0 scans/nmap/target_20250108.txt vuln claude"
}

if [ $# -lt 1 ]; then
    show_usage
    exit 1
fi

SCAN_FILE=$1
ANALYSIS_TYPE=${2:-vuln}
AI_CHOICE=${3:-claude}
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

if [ ! -f "$SCAN_FILE" ]; then
    echo -e "${RED}[-] Error: Scan file not found: $SCAN_FILE${NC}"
    exit 1
fi

OUTPUT_DIR="$HOME/bugbounty-toolkit/ai-integration/outputs"
mkdir -p "$OUTPUT_DIR"

# Define analysis prompts
get_prompt() {
    local type=$1
    case $type in
        vuln)
            echo "Analyze these scan results and identify potential vulnerabilities. For each finding, provide: 1) Vulnerability type, 2) Severity, 3) Exploitation difficulty, 4) Recommended next steps for validation."
            ;;
        report)
            echo "Based on these scan results, generate a professional bug bounty report. Include: Summary, Technical Details, Impact Analysis, Proof of Concept steps, and Remediation recommendations. Format for HackerOne/Bugcrowd submission."
            ;;
        exploit)
            echo "Analyze these results and suggest exploitation strategies. Include specific payloads, tools to use, and step-by-step exploitation approach. Focus on practical, safe testing methods."
            ;;
        recon)
            echo "Analyze these reconnaissance results and provide: 1) High-value targets identified, 2) Attack surface analysis, 3) Technology stack vulnerabilities, 4) Recommended next enumeration steps, 5) Priority targets for testing."
            ;;
        validate)
            echo "Review these findings and assess: 1) Are these legitimate vulnerabilities?, 2) What is the real-world impact?, 3) How to create a valid POC?, 4) Is this reportable on bug bounty platforms?"
            ;;
        *)
            echo "Analyze these security scan results and provide actionable insights."
            ;;
    esac
}

analyze_with_ai() {
    local ai_tool=$1
    local prompt=$2
    local output_file=$3

    echo -e "${BLUE}[*] Analyzing with $ai_tool...${NC}"

    # Create a temporary file with scan results
    TEMP_SCAN="/tmp/scan_$TIMESTAMP.txt"
    cat "$SCAN_FILE" > "$TEMP_SCAN"

    # Execute AI analysis on Kali machine
    ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "$ai_tool \"$prompt\" < \$(cat)" < "$TEMP_SCAN" | tee "$output_file"

    rm "$TEMP_SCAN"
    echo -e "${GREEN}[+] Analysis saved to: $output_file${NC}"
}

BASENAME=$(basename "$SCAN_FILE" .txt)

# Run analysis
case $AI_CHOICE in
    claude)
        OUTPUT_FILE="$OUTPUT_DIR/${BASENAME}_claude_${ANALYSIS_TYPE}_${TIMESTAMP}.md"
        PROMPT=$(get_prompt "$ANALYSIS_TYPE")
        analyze_with_ai "claude-cli" "$PROMPT" "$OUTPUT_FILE"
        ;;
    gemini)
        OUTPUT_FILE="$OUTPUT_DIR/${BASENAME}_gemini_${ANALYSIS_TYPE}_${TIMESTAMP}.md"
        PROMPT=$(get_prompt "$ANALYSIS_TYPE")
        analyze_with_ai "gemini-cli" "$PROMPT" "$OUTPUT_FILE"
        ;;
    both)
        echo -e "${YELLOW}[*] Running analysis with both Claude and Gemini...${NC}"

        CLAUDE_OUTPUT="$OUTPUT_DIR/${BASENAME}_claude_${ANALYSIS_TYPE}_${TIMESTAMP}.md"
        GEMINI_OUTPUT="$OUTPUT_DIR/${BASENAME}_gemini_${ANALYSIS_TYPE}_${TIMESTAMP}.md"
        PROMPT=$(get_prompt "$ANALYSIS_TYPE")

        analyze_with_ai "claude-cli" "$PROMPT" "$CLAUDE_OUTPUT"
        analyze_with_ai "gemini-cli" "$PROMPT" "$GEMINI_OUTPUT"

        # Create comparison
        echo -e "${BLUE}[*] Creating comparison analysis...${NC}"
        COMPARE_OUTPUT="$OUTPUT_DIR/${BASENAME}_comparison_${TIMESTAMP}.md"
        echo "# AI Analysis Comparison - $BASENAME" > "$COMPARE_OUTPUT"
        echo "Generated: $(date)" >> "$COMPARE_OUTPUT"
        echo "" >> "$COMPARE_OUTPUT"
        echo "## Claude Analysis" >> "$COMPARE_OUTPUT"
        cat "$CLAUDE_OUTPUT" >> "$COMPARE_OUTPUT"
        echo "" >> "$COMPARE_OUTPUT"
        echo "---" >> "$COMPARE_OUTPUT"
        echo "" >> "$COMPARE_OUTPUT"
        echo "## Gemini Analysis" >> "$COMPARE_OUTPUT"
        cat "$GEMINI_OUTPUT" >> "$COMPARE_OUTPUT"

        echo -e "${GREEN}[+] Comparison saved to: $COMPARE_OUTPUT${NC}"
        ;;
    *)
        echo -e "${RED}[-] Unknown AI tool: $AI_CHOICE${NC}"
        exit 1
        ;;
esac

echo -e "${GREEN}[+] Analysis complete!${NC}"
