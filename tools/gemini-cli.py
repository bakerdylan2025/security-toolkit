#!/usr/bin/env python3
"""
Simple Gemini CLI wrapper for bug bounty automation
Usage: ./gemini-cli.py "your prompt here"
"""

import sys
import os

try:
    import google.generativeai as genai
except ImportError:
    print("Error: google-generativeai not installed")
    print("Install with: pip install google-generativeai")
    sys.exit(1)

def main():
    # Get API key
    api_key = os.getenv('GEMINI_API_KEY')
    if not api_key:
        print("Error: GEMINI_API_KEY environment variable not set")
        print("Set it with: export GEMINI_API_KEY='your-key-here'")
        sys.exit(1)

    # Configure Gemini
    genai.configure(api_key=api_key)

    # Get prompt from args or stdin
    if len(sys.argv) > 1:
        prompt = ' '.join(sys.argv[1:])
    else:
        # Read from stdin
        prompt = sys.stdin.read()

    if not prompt.strip():
        print("Usage: gemini-cli.py \"your prompt\"")
        print("   or: echo \"prompt\" | gemini-cli.py")
        sys.exit(1)

    try:
        # Use Gemini Flash (fastest, free tier)
        model = genai.GenerativeModel('gemini-2.0-flash-exp')

        # Generate response
        response = model.generate_content(prompt)

        # Print response
        print(response.text)

    except Exception as e:
        print(f"Error: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    main()
