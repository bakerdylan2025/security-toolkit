#!/bin/bash
# Gemini CLI - Lightweight curl-based wrapper
# Usage: ./gemini-cli.sh "your prompt"

GEMINI_API_KEY="${GEMINI_API_KEY}"

if [ -z "$GEMINI_API_KEY" ]; then
    echo "Error: GEMINI_API_KEY not set"
    echo "Set it with: export GEMINI_API_KEY='your-key'"
    exit 1
fi

# Get prompt from args or stdin
if [ -n "$1" ]; then
    PROMPT="$*"
else
    PROMPT=$(cat)
fi

if [ -z "$PROMPT" ]; then
    echo "Usage: $0 \"your prompt\""
    echo "   or: echo \"prompt\" | $0"
    exit 1
fi

# Escape prompt for JSON
ESCAPED_PROMPT=$(echo "$PROMPT" | python3 -c 'import json,sys; print(json.dumps(sys.stdin.read()))')

# Call Gemini API
RESPONSE=$(curl -s -X POST \
  "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash-exp:generateContent?key=${GEMINI_API_KEY}" \
  -H 'Content-Type: application/json' \
  -d "{\"contents\":[{\"parts\":[{\"text\":${ESCAPED_PROMPT}}]}]}")

# Extract text from response
echo "$RESPONSE" | python3 -c '
import json, sys
try:
    data = json.load(sys.stdin)
    text = data["candidates"][0]["content"]["parts"][0]["text"]
    print(text)
except Exception as e:
    print(f"Error: {e}", file=sys.stderr)
    print(json.dumps(data, indent=2), file=sys.stderr)
    sys.exit(1)
'
