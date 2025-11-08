# HackerOne Report Template

## Title
[Concise, descriptive title - e.g., "Stored XSS in Profile Bio Field Leads to Account Takeover"]

## Severity
**Rating:** [Critical/High/Medium/Low]
**CVSS Score:** [If applicable]

## Weakness
[CWE ID and name - e.g., CWE-79: Improper Neutralization of Input During Web Page Generation]

## Summary
[2-3 sentence executive summary of the vulnerability and its impact]

## Description

[Detailed technical description]

### Affected Asset
- **URL:** `https://target.com/vulnerable/endpoint`
- **Parameter:** `parameter_name`
- **HTTP Method:** POST/GET
- **Authentication Required:** Yes/No

### Vulnerability Details

[Explain the vulnerability in detail]

The application fails to properly sanitize user input in the [location], allowing attackers to [attack description].

**Root Cause:**
[Explain the underlying security flaw]

## Steps To Reproduce

1. **Setup**
   - Login to account at `https://target.com/login`
   - Navigate to `https://target.com/vulnerable/page`

2. **Exploitation**
   - Intercept request using Burp Suite
   - Modify parameter `param_name` with payload: `[payload]`
   - Forward the request

3. **Trigger**
   - [Steps to trigger the vulnerability]

4. **Observation**
   - [What happens when vulnerability is triggered]

### HTTP Request
```http
POST /api/endpoint HTTP/1.1
Host: target.com
Content-Type: application/json
Cookie: session=abc123

{
  "parameter": "malicious_payload_here"
}
```

### HTTP Response
```http
HTTP/1.1 200 OK
Content-Type: application/json

{
  "success": true,
  "data": "malicious_payload_here reflected"
}
```

## Proof of Concept

### Video/Screenshots
- `evidence/poc-01-setup.png` - Initial setup
- `evidence/poc-02-injection.png` - Payload injection
- `evidence/poc-03-execution.png` - Vulnerability triggered
- `evidence/poc-video.mp4` - Complete demonstration

### POC Code
```python
#!/usr/bin/env python3
# POC for [Vulnerability Name]

import requests

target = "https://target.com/api/endpoint"
payload = "malicious_payload"

# Exploitation code here
```

## Impact

### Attack Scenario

An attacker can exploit this vulnerability to:
1. [Impact point 1]
2. [Impact point 2]
3. [Impact point 3]

### Business Impact

- **Confidentiality:** [High/Medium/Low] - [Explanation]
- **Integrity:** [High/Medium/Low] - [Explanation]
- **Availability:** [High/Medium/Low] - [Explanation]

**Worst-case scenario:**
[Describe the most severe realistic impact]

### Affected Users
[Number/percentage of users potentially affected]

## Mitigation

### Immediate Actions
1. [Quick fix or temporary mitigation]
2. [Disable vulnerable feature if necessary]

### Permanent Fix
1. **Input Validation**
   ```python
   # Implement proper input validation
   def sanitize_input(user_input):
       # Validation logic
   ```

2. **Output Encoding**
   [Specific encoding recommendations]

3. **Additional Security Controls**
   - Implement Content Security Policy
   - Add rate limiting
   - [Other controls]

### Testing Remediation
[How to verify the fix works]

## Supporting Material/References

- OWASP Reference: [URL]
- CWE Link: https://cwe.mitre.org/data/definitions/[ID].html
- Similar Disclosed Bugs: [If applicable]
- Technical Documentation: [If helpful]

## Timeline

- **Discovered:** [Date]
- **Reported:** [Date]
- **Triaged:** [Date - filled by HackerOne]
- **Resolved:** [Date - filled by HackerOne]

---

**Testing Methodology:** Responsible Disclosure - Limited testing to confirm vulnerability only
**No User Data:** No sensitive data was accessed or exfiltrated during testing
**Safe POC:** Proof of concept is non-destructive and can be safely tested
