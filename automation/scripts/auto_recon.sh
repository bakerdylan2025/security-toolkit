#!/bin/bash

# --- AI-Assisted Reconnaissance Script ---
# Cross-platform: Works on both Kali/Desktop Linux and Termux
# This script is designed to be as hands-off as possible.
# It's called by the Claude Web UI and executed by a desktop or Termux agent.
#
# Usage: ./auto_recon.sh <target_domain>
# Example: ./auto_recon.sh example.com

set -e

# --- Platform Detection ---
detect_platform() {
    if [ -d "/data/data/com.termux" ]; then
        echo "termux"
    else
        echo "desktop"
    fi
}

PLATFORM=$(detect_platform)

# --- 1. Setup ---
TARGET_DOMAIN=$1

if [ -z "$TARGET_DOMAIN" ]; then
    echo "Usage: $0 <target_domain>"
    exit 1
fi

# Determine base directory
if [ "$PLATFORM" = "termux" ]; then
    BASE_DIR="$HOME/bugbounty-toolkit"
else
    BASE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
fi

TARGET_DIR="$BASE_DIR/targets/active/$TARGET_DOMAIN"
RECON_DIR="$TARGET_DIR/recon"
RESULTS_DIR="$BASE_DIR/recon/$TARGET_DOMAIN"

# Platform-specific wordlist paths
if [ "$PLATFORM" = "termux" ]; then
    WORDLIST_DNS="$BASE_DIR/tools/wordlists/subdomains.txt"
    WORDLIST_WEB="$BASE_DIR/tools/wordlists/common.txt"
else
    WORDLIST_DNS="/usr/share/wordlists/dns/deepmagic.com_top50000.txt"
    WORDLIST_WEB="/usr/share/wordlists/dirb/common.txt"
fi

# Create directories
mkdir -p "$TARGET_DIR"
mkdir -p "$RECON_DIR"
mkdir -p "$RESULTS_DIR"

echo "===============================================" | tee -a "$TARGET_DIR/notes.md"
echo "  Recon on $TARGET_DOMAIN" | tee -a "$TARGET_DIR/notes.md"
echo "  Platform: $PLATFORM" | tee -a "$TARGET_DIR/notes.md"
echo "  Date: $(date)" | tee -a "$TARGET_DIR/notes.md"
echo "===============================================" | tee -a "$TARGET_DIR/notes.md"

# --- Check Tool Availability ---
check_tool() {
    if command -v "$1" &> /dev/null; then
        echo "[✓] $1 found"
        return 0
    else
        echo "[!] $1 not found - skipping"
        return 1
    fi
}

# --- 2. Subdomain Enumeration ---
echo ""
echo "[*] Phase 1: Subdomain Enumeration"

# Subfinder
if check_tool subfinder; then
    echo "[*] Running Subfinder..."
    subfinder -d "$TARGET_DOMAIN" -o "$RECON_DIR/subfinder.txt" -silent
    cp "$RECON_DIR/subfinder.txt" "$RESULTS_DIR/subfinder.txt"
fi

# Amass
if check_tool amass; then
    echo "[*] Running Amass (passive)..."
    amass enum -passive -d "$TARGET_DOMAIN" -o "$RECON_DIR/amass.txt"
    cp "$RECON_DIR/amass.txt" "$RESULTS_DIR/amass.txt"
fi

# Assetfinder (Termux-friendly alternative)
if check_tool assetfinder; then
    echo "[*] Running Assetfinder..."
    assetfinder --subs-only "$TARGET_DOMAIN" > "$RECON_DIR/assetfinder.txt"
    cp "$RECON_DIR/assetfinder.txt" "$RESULTS_DIR/assetfinder.txt"
fi

# Manual DNS enumeration if no tools available
if [ ! -f "$RECON_DIR/subfinder.txt" ] && [ ! -f "$RECON_DIR/amass.txt" ] && [ ! -f "$RECON_DIR/assetfinder.txt" ]; then
    echo "[*] Running basic DNS enumeration..."
    echo "$TARGET_DOMAIN" > "$RECON_DIR/subdomains_all.txt"
    echo "www.$TARGET_DOMAIN" >> "$RECON_DIR/subdomains_all.txt"
    echo "api.$TARGET_DOMAIN" >> "$RECON_DIR/subdomains_all.txt"
    echo "dev.$TARGET_DOMAIN" >> "$RECON_DIR/subdomains_all.txt"
    echo "staging.$TARGET_DOMAIN" >> "$RECON_DIR/subdomains_all.txt"
else
    # Combine and unique subdomains
    cat "$RECON_DIR"/subfinder.txt "$RECON_DIR"/amass.txt "$RECON_DIR"/assetfinder.txt 2>/dev/null | sort -u > "$RECON_DIR/subdomains_all.txt"
fi

SUBDOMAIN_COUNT=$(wc -l < "$RECON_DIR/subdomains_all.txt")
echo "[✓] Found $SUBDOMAIN_COUNT subdomains"
cp "$RECON_DIR/subdomains_all.txt" "$RESULTS_DIR/subdomains_all.txt"

# --- 3. Live Host Discovery ---
echo ""
echo "[*] Phase 2: Live Host Discovery"

if check_tool httpx; then
    echo "[*] Running HTTPX on all subdomains..."
    cat "$RECON_DIR/subdomains_all.txt" | httpx -silent -o "$RECON_DIR/live_hosts.txt"
elif check_tool httprobe; then
    echo "[*] Running HTTProbe on all subdomains..."
    cat "$RECON_DIR/subdomains_all.txt" | httprobe > "$RECON_DIR/live_hosts.txt"
else
    echo "[!] No HTTP probing tool found - using all subdomains as targets"
    cp "$RECON_DIR/subdomains_all.txt" "$RECON_DIR/live_hosts.txt"
fi

LIVE_COUNT=$(wc -l < "$RECON_DIR/live_hosts.txt")
echo "[✓] Found $LIVE_COUNT live hosts"
cp "$RECON_DIR/live_hosts.txt" "$RESULTS_DIR/live_hosts.txt"

# --- 4. Port Scanning (on Live Hosts) ---
echo ""
echo "[*] Phase 3: Port Scanning"

if check_tool nmap; then
    echo "[*] Running Nmap on live hosts (this may take a while)..."
    if [ "$PLATFORM" = "termux" ]; then
        # Termux: Lighter scan (no root required)
        nmap -iL "$RECON_DIR/live_hosts.txt" -T4 -p 80,443,8080,8443 -oX "$RECON_DIR/nmap_results.xml" -oN "$RECON_DIR/nmap_results.txt"
    else
        # Desktop: Full scan
        nmap -iL "$RECON_DIR/live_hosts.txt" -T4 -F -oX "$RECON_DIR/nmap_results.xml" -oN "$RECON_DIR/nmap_results.txt"
    fi
    cp "$RECON_DIR/nmap_results."* "$RESULTS_DIR/"
    echo "[✓] Nmap scan complete"
else
    echo "[!] Nmap not found - skipping port scan"
fi

# --- 5. Web Content Discovery (on Live Hosts) ---
echo ""
echo "[*] Phase 4: Web Content Discovery"

if [ ! -f "$WORDLIST_WEB" ]; then
    echo "[!] Wordlist not found at $WORDLIST_WEB"
    echo "[*] Creating basic wordlist..."
    mkdir -p "$(dirname "$WORDLIST_WEB")"
    cat > "$WORDLIST_WEB" <<EOF
admin
api
backup
config
dashboard
dev
login
panel
test
upload
EOF
fi

if check_tool dirsearch; then
    echo "[*] Running Dirsearch on live hosts..."
    dirsearch -L "$RECON_DIR/live_hosts.txt" -w "$WORDLIST_WEB" -e php,asp,aspx,jsp,html,txt,config -f -o "$RECON_DIR/dirsearch_results.txt"
    cp "$RECON_DIR/dirsearch_results.txt" "$RESULTS_DIR/"
elif check_tool ffuf; then
    echo "[*] Running FFUF on live hosts..."
    while read -r url; do
        ffuf -u "$url/FUZZ" -w "$WORDLIST_WEB" -mc 200,204,301,302,307,401,403 -o "$RECON_DIR/ffuf_${url//[^a-zA-Z0-9]/_}.json" -s
    done < "$RECON_DIR/live_hosts.txt"
    cp "$RECON_DIR"/ffuf_*.json "$RESULTS_DIR/" 2>/dev/null || true
elif check_tool gobuster; then
    echo "[*] Running Gobuster on live hosts..."
    while read -r url; do
        gobuster dir -u "$url" -w "$WORDLIST_WEB" -q -o "$RECON_DIR/gobuster_${url//[^a-zA-Z0-9]/_}.txt"
    done < "$RECON_DIR/live_hosts.txt"
    cp "$RECON_DIR"/gobuster_*.txt "$RESULTS_DIR/" 2>/dev/null || true
else
    echo "[!] No directory bruteforcing tool found - skipping"
fi

# --- 6. Additional Recon (Technology Detection) ---
echo ""
echo "[*] Phase 5: Technology Detection"

if check_tool whatweb; then
    echo "[*] Running WhatWeb..."
    whatweb -i "$RECON_DIR/live_hosts.txt" --log-xml="$RECON_DIR/whatweb.xml" --log-brief="$RECON_DIR/whatweb.txt"
    cp "$RECON_DIR/whatweb."* "$RESULTS_DIR/" 2>/dev/null || true
fi

if check_tool wafw00f; then
    echo "[*] Running WAF detection..."
    wafw00f -i "$RECON_DIR/live_hosts.txt" -o "$RECON_DIR/waf_detection.txt"
    cp "$RECON_DIR/waf_detection.txt" "$RESULTS_DIR/"
fi

# --- 7. Generate Summary ---
echo ""
echo "[*] Generating summary..."

cat > "$TARGET_DIR/recon_summary.md" <<EOF
# Recon Summary: $TARGET_DOMAIN

**Date:** $(date)
**Platform:** $PLATFORM

## Statistics
- Subdomains found: $SUBDOMAIN_COUNT
- Live hosts: $LIVE_COUNT

## Files Generated
- Subdomains: \`recon/subdomains_all.txt\`
- Live hosts: \`recon/live_hosts.txt\`
- Nmap results: \`recon/nmap_results.xml\`
- Web discovery: \`recon/dirsearch_results.txt\`

## Next Steps
1. Review nmap results for interesting ports
2. Check web discovery for sensitive endpoints
3. Run vulnerability scanning on interesting targets
4. Manual testing of identified endpoints

## AI Analysis Command
\`\`\`bash
# Analyze nmap results
bb-hunt analyze recon/nmap_results.xml

# Analyze web discovery
bb-hunt analyze recon/dirsearch_results.txt
\`\`\`
EOF

cp "$TARGET_DIR/recon_summary.md" "$RESULTS_DIR/summary.md"

# --- 8. Completion ---
echo ""
echo "==============================================="
echo "  ✓ Recon Complete!"
echo "==============================================="
echo "Results saved in:"
echo "  - $TARGET_DIR/recon/"
echo "  - $RESULTS_DIR/"
echo ""
echo "View summary: cat $TARGET_DIR/recon_summary.md"
echo ""
echo "Next: Use AI to analyze results"
echo "  bb-hunt analyze $TARGET_DOMAIN"
echo "==============================================="

# Update target tracking
echo "$(date): Recon completed - $SUBDOMAIN_COUNT subdomains, $LIVE_COUNT live hosts" >> "$TARGET_DIR/timeline.md"
