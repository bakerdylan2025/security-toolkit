#!/bin/bash
# Report Validation - Ensures report meets platform standards

REPORT_FILE=$1
PLATFORM=${2:-hackerone}

if [ ! -f "$REPORT_FILE" ]; then
    echo "Error: Report file not found: $REPORT_FILE"
    exit 1
fi

echo "=== Report Validation ==="
echo "File: $REPORT_FILE"
echo "Platform: $PLATFORM"
echo ""

SCORE=0
MAX_SCORE=10
ISSUES=()

# Check 1: Has title
if grep -q "^#\|^Title:" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Title present"
else
    ISSUES+=("Missing title")
    echo "✗ Missing title"
fi

# Check 2: Has severity
if grep -qi "severity\|critical\|high\|medium\|low" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Severity specified"
else
    ISSUES+=("Missing severity")
    echo "✗ Missing severity"
fi

# Check 3: Has description
if grep -qi "description\|summary" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Description present"
else
    ISSUES+=("Missing description")
    echo "✗ Missing description"
fi

# Check 4: Has reproduction steps
if grep -qi "steps\|reproduce\|reproduction" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Reproduction steps present"
else
    ISSUES+=("Missing reproduction steps")
    echo "✗ Missing reproduction steps"
fi

# Check 5: Has impact analysis
if grep -qi "impact\|consequence\|risk" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Impact analysis present"
else
    ISSUES+=("Missing impact analysis")
    echo "✗ Missing impact analysis"
fi

# Check 6: Has POC
if grep -qi "proof of concept\|poc\|demonstration" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ POC mentioned"
else
    ISSUES+=("Missing POC")
    echo "✗ Missing POC"
fi

# Check 7: Has evidence references
if grep -q "screenshot\|evidence\|\.png\|\.jpg\|\.mp4" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Evidence referenced"
else
    ISSUES+=("Missing evidence references")
    echo "✗ Missing evidence references"
fi

# Check 8: Has remediation
if grep -qi "remediation\|fix\|mitigation\|recommendation" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Remediation present"
else
    ISSUES+=("Missing remediation")
    echo "✗ Missing remediation"
fi

# Check 9: Technical details
if grep -q "http\|curl\|request\|response\|payload" "$REPORT_FILE"; then
    ((SCORE++))
    echo "✓ Technical details present"
else
    ISSUES+=("Missing technical details")
    echo "✗ Missing technical details"
fi

# Check 10: Professional formatting
WORD_COUNT=$(wc -w < "$REPORT_FILE")
if [ $WORD_COUNT -gt 200 ]; then
    ((SCORE++))
    echo "✓ Adequate detail ($WORD_COUNT words)"
else
    ISSUES+=("Report too short ($WORD_COUNT words)")
    echo "✗ Report too short ($WORD_COUNT words)"
fi

echo ""
echo "=== Validation Result ==="
echo "Score: $SCORE/$MAX_SCORE"

if [ $SCORE -ge 9 ]; then
    echo "Status: ✓ VALID - Ready for submission"
    echo "Quality: Excellent"
    exit 0
elif [ $SCORE -ge 7 ]; then
    echo "Status: ⚠ NEEDS REVIEW - Mostly complete"
    echo "Quality: Good"
    echo ""
    echo "Issues to address:"
    printf '%s\n' "${ISSUES[@]}"
    exit 1
else
    echo "Status: ✗ INVALID - Not ready for submission"
    echo "Quality: Poor"
    echo ""
    echo "Critical issues:"
    printf '%s\n' "${ISSUES[@]}"
    exit 2
fi
