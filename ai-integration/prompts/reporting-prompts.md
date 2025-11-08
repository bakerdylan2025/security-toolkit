# Report Writing Prompts

## Complete Vulnerability Report
```
Please write a professional bug bounty report for:

Vulnerability Type: [XSS, SQLi, SSRF, etc.]
Severity: [Critical/High/Medium/Low]
Target: [URL/application]

Details:
- Vulnerable parameter: [name]
- Payload used: [payload]
- Impact: [describe impact]
- Steps to reproduce: [brief steps]
- Evidence: [reference screenshots]

Format as a complete HackerOne/Bugcrowd style report with:
1. Summary
2. Description
3. Steps to Reproduce
4. Impact Analysis
5. Remediation Recommendations
6. References
```

## Impact Analysis
```
I found [vulnerability type] in [location].

Help me articulate the business impact:
- What data is at risk?
- What actions can an attacker perform?
- What is the worst-case scenario?
- How would this affect users/business?

Write a compelling impact section for severity [level].
```

## Remediation Recommendations
```
Vulnerability: [type]
Context: [where it occurs]
Current implementation: [describe]

Provide:
1. Immediate fix recommendations
2. Long-term security improvements
3. Code examples (if applicable)
4. Best practices to prevent recurrence
```

## Report Improvement
```
Review and improve this vulnerability report:

[paste your draft report]

Suggestions for:
1. Clarity and professionalism
2. Technical accuracy
3. Impact articulation
4. Missing information
5. Better structure/formatting
```

## Proof of Concept Documentation
```
Create a professional POC for:

Vulnerability: [type]
Attack scenario: [describe]
Required steps: [list]

Include:
1. Environment setup
2. Step-by-step exploitation
3. Expected vs actual results
4. Screenshots/evidence references
5. Cleanup steps (if needed)
```
