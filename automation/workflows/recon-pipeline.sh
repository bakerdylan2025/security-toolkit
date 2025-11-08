#!/bin/bash
# Recon Pipeline - Called by bb-hunt for full recon
# Usage: recon-pipeline.sh <target>

set -e

TARGET=$1
TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if [ -z "$TARGET" ]; then
    echo "Usage: $0 <target>"
    exit 1
fi

echo "[*] Starting recon pipeline for $TARGET"

# Call the auto_recon script
bash "$TOOLKIT_DIR/automation/scripts/auto_recon.sh" "$TARGET"

echo "[✓] Recon pipeline complete"
