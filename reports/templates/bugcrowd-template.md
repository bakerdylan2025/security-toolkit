# Bugcrowd Report Template

## Submission Title
[Clear, concise title - e.g., "Authentication Bypass via JWT Algorithm Confusion"]

## Target
**Program:** [Program Name]
**Asset:** [Specific URL/application/API]
**Severity:** [P1/P2/P3/P4]

## Vulnerability Category
[Select from Bugcrowd VRT]
- e.g., "Broken Authentication and Session Management > Authentication Bypass"
- VRT Link: https://bugcrowd.com/vulnerability-rating-taxonomy

## Summary
[Brief executive summary - 2-3 sentences describing the vulnerability and impact]

## Impact
[Detailed impact analysis - what can an attacker do?]

This vulnerability allows an attacker to:
- [Impact 1]
- [Impact 2]
- [Impact 3]

**Risk Level Justification:**
[Explain why you rated it at this severity level per Bugcrowd VRT]

## Environment
- **Operating System:** [e.g., Kali Linux, macOS, etc.]
- **Browser:** [If web app - Chrome 120.0, Firefox 121.0, etc.]
- **Tool Versions:** [Burp Suite Pro 2024.1, etc.]

## Steps to Reproduce

### Prerequisites
- Account with [role/permissions]
- [Any other requirements]

### Reproduction Steps

**Step 1: [Action]**
```bash
# Command or action performed
curl -X POST https://target.com/api/endpoint
```
Expected: [What should happen]
Actual: [What actually happens]

**Step 2: [Action]**
[Detailed instructions with screenshots]

**Step 3: [Trigger Vulnerability]**
[Final steps to demonstrate impact]

### Evidence

**Screenshot 1:** `evidence/bugcrowd-step1.png`
[Description of what screenshot shows]

**Screenshot 2:** `evidence/bugcrowd-step2.png`
[Description]

**Video POC:** `evidence/bugcrowd-poc.mp4`
[Description of video contents]

## Technical Details

### Vulnerable Component
```
URL: https://target.com/vulnerable/endpoint
Parameter: parameter_name
Method: POST
```

### Request/Response

**Malicious Request:**
```http
POST /api/vulnerable HTTP/1.1
Host: target.com
Content-Type: application/json

{
  "exploit": "payload"
}
```

**Vulnerable Response:**
```http
HTTP/1.1 200 OK

{
  "status": "exploited"
}
```

### Root Cause Analysis
[Technical explanation of why the vulnerability exists]

The vulnerability exists because:
1. [Root cause reason 1]
2. [Root cause reason 2]

## Proof of Concept

### Automated POC Script
```python
#!/usr/bin/env python3
"""
POC for [Vulnerability Name]
Platform: Bugcrowd - [Program Name]
Severity: [P1/P2/P3/P4]
"""

import requests

def exploit():
    target = "https://target.com/api/endpoint"
    payload = {"param": "malicious_value"}

    response = requests.post(target, json=payload)
    print(f"Status: {response.status_code}")
    print(f"Response: {response.text}")

if __name__ == "__main__":
    exploit()
```

### POC Output
```
[Paste actual output from running POC]
```

## Remediation Recommendations

### Recommended Fix
[Specific code-level or configuration recommendations]

```python
# BEFORE (Vulnerable):
def vulnerable_function(user_input):
    return execute(user_input)

# AFTER (Secure):
def secure_function(user_input):
    sanitized = validate_and_sanitize(user_input)
    return execute(sanitized)
```

### Defense in Depth
Additional security measures to implement:
1. [Security control 1]
2. [Security control 2]
3. [Security control 3]

### References
- OWASP: [Relevant OWASP link]
- CWE: https://cwe.mitre.org/data/definitions/[ID].html
- [Other relevant security resources]

## Testing Notes

**Scope Compliance:** This testing was performed within the program's defined scope
**Safe Testing:** All tests were non-destructive and did not access/modify user data
**Disclosure:** This vulnerability has not been publicly disclosed or reported elsewhere

## Researcher Information
- **Name/Handle:** [Your name]
- **Previous Submissions:** [If returning researcher]

---

## For Bugcrowd Triage Team

**Suggested Priority:** [P1/P2/P3/P4]
**Suggested Bounty:** [If applicable - based on program's published ranges]
**VRT Classification:** [Full VRT path]

**Similar Past Reports:** [Reference any similar accepted reports if helpful]
