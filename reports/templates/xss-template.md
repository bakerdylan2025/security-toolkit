# Cross-Site Scripting (XSS) Vulnerability Report

## Summary
[Brief one-line description of the vulnerability]

**Severity:** [Critical/High/Medium/Low]
**Vulnerability Type:** Cross-Site Scripting (XSS) - [Reflected/Stored/DOM-based]
**Asset:** [URL or application name]
**Discovered:** [Date]

## Description

[Detailed description of the vulnerability]

The application fails to properly sanitize user input in [location], allowing an attacker to inject malicious JavaScript code. This [reflected/stored/DOM-based] XSS vulnerability can be exploited to:

- Execute arbitrary JavaScript in victim's browser
- Steal session tokens/cookies
- Perform actions on behalf of the victim
- Redirect users to malicious sites
- [Other specific impacts]

## Steps to Reproduce

1. Navigate to: `[URL]`
2. [Step 2]
3. [Step 3]
4. Observe that the JavaScript payload executes

**Vulnerable Parameter:** `[parameter name]`

**Payload Used:**
```
[Your XSS payload]
```

**Request:**
```http
[Full HTTP request]
```

**Response:**
```http
[Relevant portion of response showing payload execution]
```

## Proof of Concept

[Detailed POC with screenshots]

1. Screenshot: `evidence/screenshots/xss-01-injection.png`
2. Screenshot: `evidence/screenshots/xss-02-execution.png`

## Impact

**Attack Scenario:**

[Describe a realistic attack scenario]

**Potential Damage:**
- Account takeover via session hijacking
- Data theft (credentials, personal information)
- Malware distribution
- Phishing attacks
- Defacement
- [Other impacts specific to this vulnerability]

**CVSS Score:** [If applicable]

## Remediation

**Immediate Fix:**
1. Implement proper input validation on parameter `[name]`
2. Apply output encoding based on context (HTML entity encoding, JavaScript encoding, etc.)
3. Use Content Security Policy (CSP) headers

**Code Example:**
```javascript
// Instead of:
element.innerHTML = userInput;

// Use:
element.textContent = userInput;
// or
element.innerHTML = DOMPurify.sanitize(userInput);
```

**Long-term Recommendations:**
- Implement a Web Application Firewall (WAF)
- Use automated security scanning in CI/CD
- Conduct regular security audits
- Implement strict Content Security Policy
- Use security headers (X-XSS-Protection, etc.)

## References

- OWASP XSS Guide: https://owasp.org/www-community/attacks/xss/
- CWE-79: https://cwe.mitre.org/data/definitions/79.html
- [Other relevant references]

---

**Reporter:** [Your name/handle]
**Contact:** [Email/Discord/etc.]
**Report ID:** [Internal tracking ID]
