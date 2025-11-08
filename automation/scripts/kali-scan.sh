#!/bin/bash
# Kali Tools Integration Script
# Executes security tools on Kali machine and returns results for AI analysis

# Configuration
KALI_HOST="${KALI_HOST:-kali.local}"
KALI_USER="${KALI_USER:-kali}"
KALI_KEY="${KALI_KEY:-~/.ssh/id_rsa}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

show_usage() {
    echo "Usage: $0 <tool> <target> [options]"
    echo ""
    echo "Common tools:"
    echo "  nmap          - Network scanning"
    echo "  nuclei        - Vulnerability scanning"
    echo "  subfinder     - Subdomain enumeration"
    echo "  httpx         - HTTP probe"
    echo "  ffuf          - Fuzzing"
    echo "  sqlmap        - SQL injection"
    echo "  nikto         - Web scanner"
    echo ""
    echo "Examples:"
    echo "  $0 nmap target.com \"-sV -sC\""
    echo "  $0 nuclei target.com \"-t cves/\""
    echo "  $0 subfinder target.com"
}

if [ $# -lt 2 ]; then
    show_usage
    exit 1
fi

TOOL=$1
TARGET=$2
OPTIONS=$3
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_DIR="$HOME/bugbounty-toolkit/scans/${TOOL}"
mkdir -p "$OUTPUT_DIR"
OUTPUT_FILE="$OUTPUT_DIR/${TARGET//[\/:]/_}_${TIMESTAMP}.txt"

echo -e "${GREEN}[+] Running $TOOL on Kali machine...${NC}"
echo -e "${YELLOW}[*] Target: $TARGET${NC}"
echo -e "${YELLOW}[*] Output: $OUTPUT_FILE${NC}"

# Execute tool on Kali machine
case $TOOL in
    nmap)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "nmap $OPTIONS $TARGET" | tee "$OUTPUT_FILE"
        ;;
    nuclei)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "nuclei -u $TARGET $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    subfinder)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "subfinder -d $TARGET $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    httpx)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "echo $TARGET | httpx $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    ffuf)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "ffuf -u $TARGET $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    sqlmap)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "sqlmap -u $TARGET $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    nikto)
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "nikto -h $TARGET $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    custom)
        # Allow custom commands
        ssh -i "$KALI_KEY" "$KALI_USER@$KALI_HOST" "$TARGET $OPTIONS" | tee "$OUTPUT_FILE"
        ;;
    *)
        echo -e "${RED}[-] Unknown tool: $TOOL${NC}"
        echo "Use 'custom' for arbitrary commands"
        exit 1
        ;;
esac

echo -e "${GREEN}[+] Scan complete! Results saved to: $OUTPUT_FILE${NC}"
echo -e "${YELLOW}[*] Run AI analysis: ./ai-analyze.sh $OUTPUT_FILE${NC}"
