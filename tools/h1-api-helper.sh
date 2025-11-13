#!/bin/bash
# HackerOne API Helper Script
# Fetches reports, comments, and status updates

H1_TOKEN_FILE="$HOME/.h1-token"
OUTPUT_DIR="$HOME/bugbounty-toolkit/reports/h1-sync"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Check if token file exists
if [ ! -f "$H1_TOKEN_FILE" ]; then
    echo -e "${RED}❌ API token not found!${NC}"
    echo "Please create: $H1_TOKEN_FILE"
    echo "Usage: echo 'your_token' > $H1_TOKEN_FILE"
    exit 1
fi

# Read token
H1_TOKEN=$(cat "$H1_TOKEN_FILE")

# Create output directory
mkdir -p "$OUTPUT_DIR"

# Function to make API call
h1_api_call() {
    local endpoint="$1"
    local output_file="$2"

    curl -s -X GET "https://api.hackerone.com/v1/${endpoint}" \
        -H "Accept: application/json" \
        -H "Authorization: Bearer ${H1_TOKEN}" \
        > "$output_file"

    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓${NC} Fetched: $endpoint"
    else
        echo -e "${RED}✗${NC} Failed: $endpoint"
    fi
}

# Main menu
show_menu() {
    echo ""
    echo "═══════════════════════════════════════"
    echo "   HackerOne API Helper"
    echo "═══════════════════════════════════════"
    echo ""
    echo "1. Fetch all my reports"
    echo "2. Fetch specific report details"
    echo "3. Check report status updates"
    echo "4. List inbox reports"
    echo "5. Export report to markdown"
    echo "6. Check bounty stats"
    echo "0. Exit"
    echo ""
}

# Fetch all reports
fetch_all_reports() {
    echo -e "${YELLOW}Fetching all your reports...${NC}"
    h1_api_call "reports" "$OUTPUT_DIR/all_reports.json"

    # Parse and display summary
    if command -v jq &> /dev/null; then
        echo ""
        echo "Summary:"
        jq -r '.data[] | "\(.id) - \(.attributes.title) - \(.attributes.state)"' "$OUTPUT_DIR/all_reports.json" | head -20
    fi
}

# Fetch specific report
fetch_report() {
    read -p "Enter report ID: " report_id
    echo -e "${YELLOW}Fetching report #${report_id}...${NC}"
    h1_api_call "reports/${report_id}" "$OUTPUT_DIR/report_${report_id}.json"

    # Display summary
    if command -v jq &> /dev/null; then
        echo ""
        jq -r '.data | "Title: \(.attributes.title)\nState: \(.attributes.state)\nSeverity: \(.attributes.severity_rating)\nCreated: \(.attributes.created_at)"' "$OUTPUT_DIR/report_${report_id}.json"
    fi
}

# Check status updates
check_status() {
    echo -e "${YELLOW}Checking recent activity...${NC}"
    h1_api_call "reports?filter[state][]=new,triaged,resolved&sort=-updated_at" "$OUTPUT_DIR/recent_updates.json"

    if command -v jq &> /dev/null; then
        echo ""
        echo "Recent Updates:"
        jq -r '.data[] | "\(.id) - \(.attributes.state) - Updated: \(.attributes.updated_at)"' "$OUTPUT_DIR/recent_updates.json" | head -10
    fi
}

# List inbox
list_inbox() {
    echo -e "${YELLOW}Fetching inbox reports...${NC}"
    h1_api_call "reports?filter[state][]=new,needs-more-info,triaged" "$OUTPUT_DIR/inbox.json"

    if command -v jq &> /dev/null; then
        echo ""
        echo "Inbox Reports:"
        jq -r '.data[] | "\(.id) - \(.attributes.title) - \(.attributes.state)"' "$OUTPUT_DIR/inbox.json"
    fi
}

# Export report to markdown
export_report_md() {
    read -p "Enter report ID to export: " report_id

    if [ ! -f "$OUTPUT_DIR/report_${report_id}.json" ]; then
        echo -e "${YELLOW}Fetching report first...${NC}"
        h1_api_call "reports/${report_id}" "$OUTPUT_DIR/report_${report_id}.json"
    fi

    if command -v jq &> /dev/null; then
        output_file="$OUTPUT_DIR/report_${report_id}.md"

        cat > "$output_file" << EOF
# HackerOne Report #${report_id}

**Title:** $(jq -r '.data.attributes.title' "$OUTPUT_DIR/report_${report_id}.json")
**State:** $(jq -r '.data.attributes.state' "$OUTPUT_DIR/report_${report_id}.json")
**Severity:** $(jq -r '.data.attributes.severity_rating' "$OUTPUT_DIR/report_${report_id}.json")
**Created:** $(jq -r '.data.attributes.created_at' "$OUTPUT_DIR/report_${report_id}.json")
**Updated:** $(jq -r '.data.attributes.updated_at' "$OUTPUT_DIR/report_${report_id}.json")

## Vulnerability Information

**Type:** $(jq -r '.data.attributes.vulnerability_information' "$OUTPUT_DIR/report_${report_id}.json")

## Timeline

$(jq -r '.data.relationships.activities.data[] | "- \(.type): \(.id)"' "$OUTPUT_DIR/report_${report_id}.json")

---

*Exported: $(date)*
EOF

        echo -e "${GREEN}✓${NC} Exported to: $output_file"
        cat "$output_file"
    else
        echo -e "${RED}✗${NC} jq not installed. Install with: pkg install jq"
    fi
}

# Check bounty stats
check_bounty_stats() {
    echo -e "${YELLOW}Fetching bounty statistics...${NC}"
    h1_api_call "reports?filter[bounty_awarded]=true" "$OUTPUT_DIR/bounties.json"

    if command -v jq &> /dev/null; then
        echo ""
        echo "Bounty Stats:"
        total=$(jq '.data | length' "$OUTPUT_DIR/bounties.json")
        echo "Total bounties awarded: $total"

        if [ "$total" -gt 0 ]; then
            echo ""
            echo "Recent bounties:"
            jq -r '.data[] | "\(.id) - $\(.attributes.bounty_amount) - \(.attributes.title)"' "$OUTPUT_DIR/bounties.json" | head -10
        fi
    fi
}

# Main loop
while true; do
    show_menu
    read -p "Select option: " choice

    case $choice in
        1) fetch_all_reports ;;
        2) fetch_report ;;
        3) check_status ;;
        4) list_inbox ;;
        5) export_report_md ;;
        6) check_bounty_stats ;;
        0) echo "Goodbye!"; exit 0 ;;
        *) echo -e "${RED}Invalid option${NC}" ;;
    esac

    echo ""
    read -p "Press Enter to continue..."
done
