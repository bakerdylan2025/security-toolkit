#!/bin/bash
# Scan Pipeline - Vulnerability scanning workflow
# Usage: scan-pipeline.sh <targets_file>

set -e

TARGETS_FILE=$1
TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if [ -z "$TARGETS_FILE" ]; then
    echo "Usage: $0 <targets_file>"
    exit 1
fi

if [ ! -f "$TARGETS_FILE" ]; then
    echo "Error: Targets file not found: $TARGETS_FILE"
    exit 1
fi

echo "[*] Starting vulnerability scan pipeline"
echo "[*] Targets file: $TARGETS_FILE"

# Count targets
TARGET_COUNT=$(wc -l < "$TARGETS_FILE")
echo "[*] Scanning $TARGET_COUNT targets"

# Create output directory
OUTPUT_DIR="$(dirname "$TARGETS_FILE")/scan_results_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUTPUT_DIR"

# Scan each target
while read -r target; do
    echo "[*] Scanning: $target"

    # Basic nmap scan
    if command -v nmap &>/dev/null; then
        nmap -sV -T4 -p 80,443,8080,8443 "$target" -oN "$OUTPUT_DIR/nmap_$(echo $target | tr '/:' '_').txt" 2>&1 || true
    fi

    # Check for common web vulnerabilities with curl
    if command -v curl &>/dev/null; then
        # Test for directory listing
        curl -s "$target" -o "$OUTPUT_DIR/response_$(echo $target | tr '/:' '_').html" 2>&1 || true

        # Check robots.txt
        curl -s "$target/robots.txt" -o "$OUTPUT_DIR/robots_$(echo $target | tr '/:' '_').txt" 2>&1 || true

        # Check .git exposure
        curl -s "$target/.git/config" -o "$OUTPUT_DIR/git_$(echo $target | tr '/:' '_').txt" 2>&1 || true
    fi

done < "$TARGETS_FILE"

# Consolidate findings
cat "$OUTPUT_DIR"/*.txt > "$OUTPUT_DIR/all-findings.txt" 2>/dev/null || true

echo "[✓] Scan pipeline complete"
echo "[*] Results saved to: $OUTPUT_DIR"
echo "[*] All findings: $OUTPUT_DIR/all-findings.txt"
