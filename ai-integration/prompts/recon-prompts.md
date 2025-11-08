# Reconnaissance Prompts

## Subdomain Analysis
```
I have discovered the following subdomains for [target.com]:
[paste subdomain list]

Please:
1. Identify high-value targets (admin, api, dev, staging, etc.)
2. Suggest testing priorities
3. Flag potential subdomain takeover candidates
4. Recommend next enumeration steps
```

## Technology Stack Analysis
```
Target uses the following technologies:
[paste tech stack from Wappalyzer/BuiltWith]

Please:
1. Identify known vulnerabilities for these versions
2. Suggest specific attack vectors
3. Recommend security testing approaches
4. Flag deprecated/EOL components
```

## Parameter Discovery
```
I found these parameters in the application:
[paste parameter list]

Please analyze for:
1. Potential injection points (SQLi, XSS, etc.)
2. IDOR candidates
3. Business logic testing targets
4. API abuse potential
```

## Endpoint Analysis
```
Discovered endpoints:
[paste endpoint list]

Please:
1. Categorize by functionality
2. Identify sensitive endpoints
3. Suggest authorization testing targets
4. Flag unusual or interesting endpoints
```

## JavaScript Analysis
```
Found JavaScript files:
[paste JS file list or code snippet]

Please analyze for:
1. Exposed API endpoints
2. Hardcoded credentials/keys
3. Client-side validation bypasses
4. Interesting functionality to test
```
