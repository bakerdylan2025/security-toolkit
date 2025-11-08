#!/bin/bash
# Kali Helper - Manage remote Kali connection
# Usage: ./kali-helper.sh <command>

TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONFIG_FILE="$TOOLKIT_DIR/config/bb-config.conf"

# Load config
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
else
    echo "Error: Config file not found. Run: bb-hunt setup"
    exit 1
fi

# Colors
G='\033[0;32m' Y='\033[1;33m' R='\033[0;31m' NC='\033[0m'

log()   { echo -e "${G}[+]${NC} $1"; }
warn()  { echo -e "${Y}[!]${NC} $1"; }
error() { echo -e "${R}[-]${NC} $1"; exit 1; }

# SSH command wrapper
kali_ssh() {
    ssh -o ConnectTimeout=5 "${KALI_USER}@${KALI_HOST}" "$@"
}

# Test connection
test_connection() {
    echo "[*] Testing Kali connection..."

    if kali_ssh "echo 'test'" >/dev/null 2>&1; then
        log "✓ SSH connection successful"

        # Check tools
        echo "[*] Checking installed tools..."

        for tool in nmap nuclei subfinder httpx; do
            if kali_ssh "command -v $tool" >/dev/null 2>&1; then
                log "✓ $tool available"
            else
                warn "✗ $tool not found"
            fi
        done

        # Check AI CLIs
        echo "[*] Checking AI CLIs..."

        if kali_ssh "command -v claude" >/dev/null 2>&1; then
            log "✓ Claude CLI available"
        else
            warn "✗ Claude CLI not found"
        fi

        if kali_ssh "python3 -c 'import google.generativeai' 2>/dev/null"; then
            log "✓ Gemini library available"
        else
            warn "✗ Gemini not configured"
        fi

        log "Connection test complete!"
    else
        error "Failed to connect to Kali at ${KALI_USER}@${KALI_HOST}"
    fi
}

# Execute command on Kali
exec_remote() {
    local cmd="$1"

    if [ -z "$cmd" ]; then
        error "Usage: $0 exec \"command\""
    fi

    echo "[*] Executing on Kali: $cmd"
    kali_ssh "$cmd"
}

# Sync results from Kali to Termux
sync_results() {
    echo "[*] Syncing results from Kali..."

    local remote_dir="/home/${KALI_USER}/bugbounty-results"
    local local_dir="$TOOLKIT_DIR/kali-results"

    mkdir -p "$local_dir"

    # Use rsync if available, otherwise scp
    if command -v rsync >/dev/null 2>&1; then
        rsync -avz "${KALI_USER}@${KALI_HOST}:${remote_dir}/" "$local_dir/"
    else
        scp -r "${KALI_USER}@${KALI_HOST}:${remote_dir}/*" "$local_dir/" 2>/dev/null || true
    fi

    log "Results synced to: $local_dir"
}

# Keep SSH connection alive
keepalive() {
    echo "[*] Starting SSH keepalive (Ctrl+C to stop)..."

    while true; do
        kali_ssh "echo keepalive" >/dev/null 2>&1 || warn "Connection lost, retrying..."
        sleep 30
    done
}

# Upload file to Kali
upload() {
    local file="$1"

    if [ -z "$file" ] || [ ! -f "$file" ]; then
        error "Usage: $0 upload <file>"
    fi

    local remote_dir="/home/${KALI_USER}/bugbounty-uploads"

    echo "[*] Uploading $file to Kali..."

    kali_ssh "mkdir -p $remote_dir"
    scp "$file" "${KALI_USER}@${KALI_HOST}:${remote_dir}/"

    log "Uploaded to: ${remote_dir}/$(basename $file)"
}

# Download file from Kali
download() {
    local remote_file="$1"
    local local_path="${2:-.}"

    if [ -z "$remote_file" ]; then
        error "Usage: $0 download <remote_file> [local_path]"
    fi

    echo "[*] Downloading from Kali: $remote_file"
    scp "${KALI_USER}@${KALI_HOST}:${remote_file}" "$local_path"

    log "Downloaded to: $local_path"
}

# Run nuclei scan on Kali
run_nuclei() {
    local target="$1"

    if [ -z "$target" ]; then
        error "Usage: $0 nuclei <target>"
    fi

    echo "[*] Running nuclei on Kali: $target"

    kali_ssh "nuclei -u '$target' -silent"
}

# Show help
show_help() {
    cat << EOF
Kali Helper - Remote Kali Management

Usage: $0 <command> [args]

Commands:
  test              Test connection and check tools
  exec "cmd"        Execute command on Kali
  sync              Sync results from Kali to Termux
  keepalive         Keep SSH connection alive
  upload <file>     Upload file to Kali
  download <file>   Download file from Kali
  nuclei <target>   Run nuclei scan on Kali
  help              Show this help

Examples:
  $0 test
  $0 exec "nmap -sV target.com"
  $0 upload wordlist.txt
  $0 nuclei https://example.com
  $0 sync

Config:
  Host: ${KALI_HOST:-not set}
  User: ${KALI_USER:-not set}
EOF
}

# Main command router
case ${1:-help} in
    test)
        test_connection
        ;;
    exec)
        exec_remote "$2"
        ;;
    sync)
        sync_results
        ;;
    keepalive)
        keepalive
        ;;
    upload)
        upload "$2"
        ;;
    download)
        download "$2" "$3"
        ;;
    nuclei)
        run_nuclei "$2"
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        error "Unknown command: $1\nRun: $0 help"
        ;;
esac
