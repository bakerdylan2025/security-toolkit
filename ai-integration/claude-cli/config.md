# Claude CLI Integration

## Purpose
Use Claude CLI for advanced analysis, report writing, and vulnerability assessment.

## Common Commands

### Vulnerability Analysis
```bash
claude-cli "Analyze this HTTP request for potential vulnerabilities: [paste request]"
```

### Report Writing
```bash
cat vulnerability-notes.txt | claude-cli "Write a professional bug bounty report for this finding"
```

### Payload Generation
```bash
claude-cli "Generate XSS payloads for testing [context]"
```

### Code Review
```bash
cat source-code.js | claude-cli "Review this code for security vulnerabilities"
```

## Workflow Integration

1. **Reconnaissance Phase**: Ask Claude to suggest enumeration strategies
2. **Scanning Phase**: Get help interpreting scan results
3. **Exploitation Phase**: Generate and refine payloads
4. **Reporting Phase**: Draft comprehensive vulnerability reports

## Tips
- Pipe scan results directly to Claude for analysis
- Use context files to maintain conversation history
- Save useful prompts in `/prompts` directory
