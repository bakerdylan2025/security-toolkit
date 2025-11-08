#!/bin/bash
# Validate Workflow - Validate POC and report quality
# Usage: validate-workflow.sh <report_file>

set -e

REPORT_FILE=$1
TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

if [ -z "$REPORT_FILE" ]; then
    echo "Usage: $0 <report_file>"
    exit 1
fi

if [ ! -f "$REPORT_FILE" ]; then
    echo "Error: Report file not found: $REPORT_FILE"
    exit 1
fi

echo "[*] Validating report: $REPORT_FILE"

# Call the validate-report script
bash "$TOOLKIT_DIR/automation/scripts/validate-report.sh" "$REPORT_FILE"

echo "[✓] Validation complete"
