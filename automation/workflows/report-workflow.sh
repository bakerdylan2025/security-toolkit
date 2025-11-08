#!/bin/bash
# Report Workflow - Generate bug bounty reports
# Usage: report-workflow.sh <findings_file> -p <platform> -s <severity> -t <type>

set -e

TOOLKIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

# Parse arguments
FINDINGS_FILE=""
PLATFORM="hackerone"
SEVERITY="medium"
TYPE="unknown"

while [[ $# -gt 0 ]]; do
    case $1 in
        -p|--platform)
            PLATFORM="$2"
            shift 2
            ;;
        -s|--severity)
            SEVERITY="$2"
            shift 2
            ;;
        -t|--type)
            TYPE="$2"
            shift 2
            ;;
        *)
            if [ -z "$FINDINGS_FILE" ]; then
                FINDINGS_FILE="$1"
            fi
            shift
            ;;
    esac
done

if [ -z "$FINDINGS_FILE" ]; then
    echo "Usage: $0 <findings_file> -p <platform> -s <severity> -t <type>"
    exit 1
fi

echo "[*] Generating bug bounty report"
echo "[*] Platform: $PLATFORM"
echo "[*] Severity: $SEVERITY"
echo "[*] Type: $TYPE"

# Select template
TEMPLATE_DIR="$TOOLKIT_DIR/reports/templates"
TEMPLATE_FILE=""

case $PLATFORM in
    hackerone)
        TEMPLATE_FILE="$TEMPLATE_DIR/hackerone-template.md"
        ;;
    bugcrowd)
        TEMPLATE_FILE="$TEMPLATE_DIR/bugcrowd-template.md"
        ;;
    immunefi)
        TEMPLATE_FILE="$TEMPLATE_DIR/immunefi-template.md"
        ;;
    *)
        TEMPLATE_FILE="$TEMPLATE_DIR/hackerone-template.md"
        ;;
esac

# Check for type-specific template
TYPE_TEMPLATE="$TEMPLATE_DIR/${TYPE}-template.md"
if [ -f "$TYPE_TEMPLATE" ]; then
    TEMPLATE_FILE="$TYPE_TEMPLATE"
fi

# Create output directory
OUTPUT_DIR="$TOOLKIT_DIR/reports/drafts/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUTPUT_DIR"

# Copy template and customize
if [ -f "$TEMPLATE_FILE" ]; then
    cp "$TEMPLATE_FILE" "$OUTPUT_DIR/report-draft.md"

    # Add findings to report
    echo "" >> "$OUTPUT_DIR/report-draft.md"
    echo "## Findings" >> "$OUTPUT_DIR/report-draft.md"
    echo "" >> "$OUTPUT_DIR/report-draft.md"
    cat "$FINDINGS_FILE" >> "$OUTPUT_DIR/report-draft.md"
else
    # Create basic report
    cat > "$OUTPUT_DIR/report-draft.md" <<EOF
# Bug Bounty Report

**Platform:** $PLATFORM
**Severity:** $SEVERITY
**Vulnerability Type:** $TYPE
**Date:** $(date)

## Summary
[Provide a clear, concise summary of the vulnerability]

## Steps to Reproduce
1. [Step 1]
2. [Step 2]
3. [Step 3]

## Impact
[Describe the potential impact]

## Proof of Concept
\`\`\`
[Your POC code/payload]
\`\`\`

## Findings
$(cat "$FINDINGS_FILE")

## Remediation
[Suggested fix]

---
Generated with BB-Hunt Toolkit
EOF
fi

echo "[✓] Report draft created: $OUTPUT_DIR/report-draft.md"
echo "[*] Next: Review and validate with: bb-hunt validate $OUTPUT_DIR/report-draft.md"
