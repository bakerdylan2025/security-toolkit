#!/bin/bash
# Web AI Helper - Formats prompts for Claude Web & Gemini Web
# Since we can't directly API into web versions, this formats questions
# for you to copy-paste

OUTPUT_DIR="$HOME/bugbounty-toolkit/ai-integration/web-prompts"
mkdir -p "$OUTPUT_DIR"

echo "═══════════════════════════════════════"
echo "   Web AI Helper"
echo "═══════════════════════════════════════"
echo ""
echo "1. Format prompt for Claude Web"
echo "2. Format prompt for Gemini Web"
echo "3. Compare responses (side-by-side)"
echo "4. Create multi-AI workflow prompt"
echo "0. Exit"
echo ""
read -p "Select option: " choice

case $choice in
    1)
        echo ""
        echo "Enter your question (press Ctrl+D when done):"
        question=$(cat)

        prompt_file="$OUTPUT_DIR/claude_web_prompt_$(date +%s).txt"
        cat > "$prompt_file" << EOF
Context: Bug bounty vulnerability analysis
Task: $question

Please provide:
1. Technical analysis
2. Security implications
3. Recommended next steps

Note: This is for authorized security testing.
EOF

        echo ""
        echo "✓ Formatted prompt saved to: $prompt_file"
        echo ""
        echo "Copy this prompt and paste into:"
        echo "https://claude.ai"
        echo ""
        cat "$prompt_file"
        ;;

    2)
        echo ""
        echo "Enter your question (press Ctrl+D when done):"
        question=$(cat)

        prompt_file="$OUTPUT_DIR/gemini_web_prompt_$(date +%s).txt"
        cat > "$prompt_file" << EOF
Bug Bounty Analysis Request

Question: $question

Please analyze this from a security perspective and provide:
- Technical assessment
- Potential impact
- Exploitation feasibility
- Mitigation recommendations

Context: Authorized security research
EOF

        echo ""
        echo "✓ Formatted prompt saved to: $prompt_file"
        echo ""
        echo "Copy this prompt and paste into:"
        echo "https://gemini.google.com"
        echo ""
        cat "$prompt_file"
        ;;

    3)
        echo ""
        echo "This will create parallel prompts for both AIs"
        echo ""
        echo "Enter your question (press Ctrl+D when done):"
        question=$(cat)

        timestamp=$(date +%s)

        # Claude version
        cat > "$OUTPUT_DIR/claude_${timestamp}.txt" << EOF
Security Analysis Request

$question

Provide detailed technical analysis with focus on:
- Code-level implications
- Attack vectors
- Severity assessment
EOF

        # Gemini version
        cat > "$OUTPUT_DIR/gemini_${timestamp}.txt" << EOF
Security Analysis Request

$question

Provide analysis focusing on:
- Practical exploitation
- Real-world impact
- Defense strategies
EOF

        echo ""
        echo "✓ Prompts created!"
        echo ""
        echo "Claude Web prompt: $OUTPUT_DIR/claude_${timestamp}.txt"
        echo "Gemini Web prompt: $OUTPUT_DIR/gemini_${timestamp}.txt"
        echo ""
        echo "Open both in browser:"
        echo "1. https://claude.ai"
        echo "2. https://gemini.google.com"
        echo ""
        echo "Paste each prompt and compare responses!"
        ;;

    4)
        echo ""
        echo "Multi-AI Workflow Creator"
        echo ""
        echo "What's your overall goal?"
        read -p "> " goal

        workflow_file="$OUTPUT_DIR/workflow_$(date +%s).md"

        cat > "$workflow_file" << EOF
# Multi-AI Workflow: $goal

## Phase 1: Initial Analysis (Gemini - Fast)
**Task:** Quick assessment and initial research
**Prompt for Gemini Web:**
\`\`\`
Analyze this bug bounty target: $goal

Provide:
1. Quick vulnerability surface analysis
2. Top 3 attack vectors to explore
3. Initial PoC approach

Keep it concise and actionable.
\`\`\`

## Phase 2: Deep Technical Analysis (Claude - Thorough)
**Task:** Detailed technical breakdown
**Prompt for Claude Web:**
\`\`\`
Based on the target: $goal

Provide comprehensive analysis:
1. Detailed attack methodology
2. Code-level exploitation techniques
3. Step-by-step PoC development
4. Impact assessment with CVSS
5. Remediation recommendations

Be thorough and technical.
\`\`\`

## Phase 3: Report Writing (Claude Code - Automated)
**Task:** Compile findings into professional report
- Use report templates in ~/bugbounty-toolkit/reports/templates/
- Include all evidence from Phase 1 & 2
- Format for HackerOne/Bugcrowd

## Execution Order:
1. Run Gemini analysis first (5 minutes)
2. Use Gemini's findings to inform Claude prompt (20 minutes)
3. Let Claude Code compile everything into report (automated)

---
Generated: $(date)
EOF

        echo ""
        echo "✓ Workflow created: $workflow_file"
        echo ""
        cat "$workflow_file"
        ;;

    0)
        echo "Goodbye!"
        exit 0
        ;;

    *)
        echo "Invalid option"
        ;;
esac
