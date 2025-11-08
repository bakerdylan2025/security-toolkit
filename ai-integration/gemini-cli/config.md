# Gemini CLI Integration

## Purpose
Use Gemini CLI for quick analysis, pattern matching, and complementary perspectives.

## Common Commands

### Quick Vulnerability Check
```bash
gemini-cli "Is this a valid SSRF vector: [URL/payload]"
```

### Subdomain Analysis
```bash
cat subdomains.txt | gemini-cli "Identify interesting subdomains for testing"
```

### Parameter Analysis
```bash
gemini-cli "Analyze these API parameters for potential injection points: [params]"
```

### Comparison Analysis
```bash
gemini-cli "Compare these two responses and identify security differences"
```

## Workflow Integration

1. **Quick Validation**: Verify if findings are legitimate
2. **Alternative Approaches**: Get different exploitation strategies
3. **Batch Processing**: Analyze large lists of endpoints/parameters
4. **Second Opinion**: Cross-check Claude's analysis

## Tips
- Use for rapid iteration during testing
- Great for processing lists and batch data
- Combine with Claude for comprehensive analysis
