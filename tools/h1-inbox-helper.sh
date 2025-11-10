#!/bin/bash
# HackerOne Inbox Helper
# Uses Claude CLI to analyze and respond to H1 messages

REPORT_DIR="$HOME/bugbounty-toolkit/reports/hackerone-responses"
mkdir -p "$REPORT_DIR"

echo "🎯 HackerOne Inbox Helper"
echo "=========================="
echo ""
echo "This script helps you:"
echo "1. Analyze feedback from analysts"
echo "2. Generate detailed responses"
echo "3. Create PoCs for your reports"
echo ""
echo "HOW TO USE:"
echo "1. Copy a message from HackerOne"
echo "2. Save it as a text file in: $REPORT_DIR/message.txt"
echo "3. Run: h1-inbox-helper.sh analyze"
echo ""

if [ "$1" == "analyze" ]; then
    if [ ! -f "$REPORT_DIR/message.txt" ]; then
        echo "❌ No message found!"
        echo "Create: $REPORT_DIR/message.txt"
        exit 1
    fi

    echo "📧 Analyzing message..."
    echo ""

    # Use Claude to analyze
    ssh dylanslaptop@100.109.124.84 "claude 'Analyze this HackerOne analyst message and tell me: 1) What are they asking for? 2) What evidence do I need? 3) Draft a professional response. Here is the message: $(cat $REPORT_DIR/message.txt)'"

elif [ "$1" == "draft" ]; then
    REPORT_ID="$2"
    if [ -z "$REPORT_ID" ]; then
        echo "Usage: h1-inbox-helper.sh draft <report_id>"
        exit 1
    fi

    echo "✍️  Drafting response for report $REPORT_ID..."
    # More functionality here

else
    echo "Commands:"
    echo "  analyze  - Analyze a saved message"
    echo "  draft    - Draft a response"
fi
