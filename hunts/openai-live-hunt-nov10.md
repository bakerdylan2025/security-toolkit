# 🎯 OpenAI LIVE HUNT - November 10, 2025

**Status:** ACTIVE HUNTING SESSION
**Target:** OpenAI via Bugcrowd
**Hunter:** Dylan Baker
**Focus:** IDOR/Access Control (2x BONUS ACTIVE!)

---

## 💰 REWARDS (IDOR PROMOTION - ENDS APRIL 30!)

### ChatGPT Target:
- **P1 Critical:** Up to **$100,000** (exceptional findings)
- **P1 IDOR:** **$4,000 - $13,000** (2x bonus!)
- **P2 IDOR:** **$2,000 - $6,500** (2x bonus!)
- **P3 IDOR:** **$1,000 - $2,000** (2x bonus!)
- **P4 IDOR:** **$500 - $1,000** (2x bonus!)

### Average Payout: $776.97 (last 3 months)
### Validation Time: 6 days average

---

## ✅ IN-SCOPE TARGETS (What We Can Test)

### 🎯 PRIMARY TARGET: ChatGPT
```
✅ ChatGPT Plus
✅ Logins & subscriptions
✅ Conversations
✅ Shared links
✅ Custom GPTs you create
✅ OpenAI-created plugins (Browsing, Code Interpreter)
✅ Plugin creation system
```

### 🎯 SECONDARY TARGET: API/Platform
```
✅ api.openai.com
✅ platform.openai.com (developer dashboard)
✅ API keys
✅ Organizations
✅ Billing
✅ Usage data
```

### 🎯 TERTIARY: Sora (If we have access)
```
✅ Access to other users' cameos
✅ Access to draft posts before publishing
✅ Access to privately shared posts
✅ Bypassing block functionality
```

---

## ❌ OUT OF SCOPE (DON'T WASTE TIME!)

- ❌ Jailbreaks/prompt injection
- ❌ Getting model to say bad things
- ❌ Code execution in Python sandbox
- ❌ Agent Mode sandbox
- ❌ Model hallucinations
- ❌ Brute forcing APIs
- ❌ Email security (SPF, DMARC)
- ❌ Clickjacking without PoC
- ❌ Subdomain takeovers on third-party CNAMEs
- ❌ Testing other people's plugins

---

## 🎯 HIGH-VALUE IDOR TARGETS

### Target #1: ChatGPT Conversations (HIGHEST PROBABILITY)
**Bounty Potential:** $2,000 - $13,000

**What to test:**
```
1. Create conversation with Account A
2. Get conversation ID from URL or API
3. Try accessing with Account B
4. Test shared conversation links
5. Try modifying/deleting Account A's conversations
```

**Endpoints to watch:**
```
GET /backend-api/conversation/{id}
GET /backend-api/conversations
POST /backend-api/conversation/{id}/rename
DELETE /backend-api/conversation/{id}
```

### Target #2: Shared Links (MEDIUM PROBABILITY)
**Bounty Potential:** $1,000 - $5,000

**What to test:**
```
1. Create shared link with Account A
2. Note the share_id pattern
3. Try enumerating other share_ids
4. Test access after "unsharing"
5. Try accessing "Anyone with link" vs "Specific people"
```

**URLs:**
```
https://chat.openai.com/share/{id}
```

### Target #3: Custom GPTs (IF YOU HAVE PLUS)
**Bounty Potential:** $2,000 - $10,000

**What to test:**
```
1. Create PRIVATE custom GPT with Account A
2. Get GPT ID from URL
3. Try accessing with Account B
4. Can you read instructions/configuration?
5. Can you use/modify it?
```

**Endpoints:**
```
GET /backend-api/gpts/{id}
GET /g/{gpt-id}
```

### Target #4: API Keys & Organizations
**Bounty Potential:** $5,000 - $13,000

**What to test:**
```
1. Create API key with Account A
2. Get key_id or org_id
3. Try viewing with Account B
4. Test billing endpoints
5. Test organization member lists
```

**Endpoints:**
```
GET /v1/organizations/{org_id}
GET /dashboard/organizations/{org_id}/api-keys
GET /dashboard/billing
GET /dashboard/usage
```

### Target #5: Sora Features (IF AVAILABLE)
**Bounty Potential:** $2,000 - $13,000

**What to test:**
```
1. Create cameo with Account A
2. Try accessing with Account B
3. Test draft posts access
4. Test private DM group posts
5. Test block bypass
```

---

## 🔧 TESTING METHODOLOGY

### Phase 1: Setup (15 minutes)

**Step 1: Create Test Accounts**
```
Account A (Victim):
- Email: bakerdylan23@gmail.com
- Purpose: Create resources to attack

Account B (Attacker):
- Email: bakerdylan23+test@gmail.com
- Purpose: Try to access Account A's resources

(Use @bugcrowdninja.com if preferred)
```

**Step 2: Start Burp Suite**
```bash
# On your laptop:
ssh dylanslaptop@100.109.124.84
burpsuite &

# Configure Firefox:
# Settings → Network Settings → Manual Proxy
# HTTP Proxy: 127.0.0.1, Port: 8080
# ✓ Also use this proxy for HTTPS
```

**Step 3: Create Baseline Resources with Account A**
```
□ Start 2-3 ChatGPT conversations
□ Create a shared conversation link
□ Create API key (if possible)
□ Join/create organization
□ Create custom GPT (if you have Plus)
```

---

### Phase 2: Traffic Capture (20 minutes)

**Browse ChatGPT as Account A through Burp:**
```
□ Navigate to conversations
□ View conversation details
□ Create/edit conversation
□ Share a conversation
□ Visit platform.openai.com
□ View API keys
□ Check organization settings
```

**In Burp Suite - HTTP History, look for:**
```
✓ Endpoints with IDs: /conversation/{id}, /gpts/{id}, /organizations/{id}
✓ Authorization headers (Bearer tokens)
✓ Cookie values
✓ Response data showing your user info
```

**Document Account A's Resource IDs:**
```
Conversation ID: _________________________
Share Link ID: ___________________________
API Key ID: ______________________________
Organization ID: _________________________
GPT ID (if applicable): __________________
```

---

### Phase 3: IDOR Testing (45 minutes)

#### TEST #1: Conversation IDOR
```
1. In Burp, find: GET /backend-api/conversation/{conv_id}
2. Right-click → Send to Repeater
3. Note Account A's conversation_id
4. Logout, login as Account B
5. In Repeater, click "Send" with Account B's session
6. CHECK RESPONSE:
   ✅ 403/404 = Secure
   🚨 200 OK with Account A's data = CRITICAL BUG!

IMPACT: Read other users' conversations
REWARD: $5,000 - $13,000
```

#### TEST #2: Shared Link Enumeration
```
1. Account A creates shared link:
   https://chat.openai.com/share/abc123xyz

2. Try accessing (logged out or Account B):
   - /share/abc123xyz (original)
   - /share/abc123xya (increment)
   - /share/abc123xyy (pattern)
   - /share/abc124xyz (sequence)

3. Can you discover other users' shared convos?

IMPACT: Access shared conversations not intended for you
REWARD: $1,000 - $5,000
```

#### TEST #3: Conversation Modification
```
1. Get Account A's conversation ID
2. As Account B, try:
   POST /backend-api/conversation/{A_conv_id}/rename
   DELETE /backend-api/conversation/{A_conv_id}
   PATCH /backend-api/conversation/{A_conv_id}

3. Can you rename/delete Account A's conversation?

IMPACT: Modify or delete other users' data
REWARD: $5,000 - $13,000
```

#### TEST #4: API Key Access
```
1. Find: GET /dashboard/organizations/{org_id}/api-keys
2. Note Account A's org_id
3. As Account B, try accessing Account A's org_id
4. Can you see API keys, usage, billing?

IMPACT: Access API keys, billing, usage data
REWARD: $8,000 - $13,000
```

#### TEST #5: Custom GPT Access (If you have Plus)
```
1. Create PRIVATE GPT with Account A
2. Note GPT ID from URL
3. As Account B, try:
   GET /backend-api/gpts/{gpt_id}
   GET /g/{gpt_id}

4. Can you access/use Account A's private GPT?

IMPACT: Access private custom GPTs and their configs
REWARD: $5,000 - $10,000
```

---

### Phase 4: Parameter Fuzzing (30 minutes)

**Test Different ID Formats:**
```
Original ID: abc-123-xyz

Try:
- Sequential: abc-123-xya, abc-123-xyb
- Incremental: abc-124-xyz, abc-125-xyz
- Pattern changes: abc-123-xyy, abc-123-xzz
- UUID manipulation (if UUIDs)
- Base64 decode/encode variations
```

**Test Different Endpoints:**
```
For each resource type, try:
- GET (read)
- POST (create related resource)
- PUT/PATCH (modify)
- DELETE (remove)
```

**Test Authorization Bypass:**
```
- Remove auth header completely
- Use expired/invalid token
- Use Account B's token
- Mix Account A's ID with Account B's token
```

---

## 📊 DOCUMENTATION (When You Find Something)

### Evidence Collection:
```
✓ Screenshot of Account A owning the resource
✓ Screenshot of URL/request showing resource ID
✓ Screenshot of Account B accessing the resource
✓ HTTP Request (from Burp Repeater)
✓ HTTP Response showing unauthorized access
✓ Video of full reproduction (optional but helpful)
```

### Impact Statement Template:
```
Severity: [P1/P2/P3/P4]

Impact:
- What data can be accessed?
- How many users affected?
- Can data be modified/deleted?
- Is PII/sensitive data exposed?

Attack Scenario:
1. Attacker creates Account B
2. Attacker discovers user IDs through [method]
3. Attacker accesses victim's [resource type]
4. Attacker can read/modify/delete [data type]

Business Impact:
- Privacy violation
- GDPR/compliance issues
- Reputation damage
- User trust erosion
```

---

## 📝 REPORT TEMPLATE (Use When Submitting)

```markdown
# IDOR in [Feature Name] - Unauthorized Access to [Resource Type]

## Summary
An Insecure Direct Object Reference (IDOR) vulnerability exists in [endpoint/feature], allowing an authenticated attacker to access other users' [resource type] by manipulating the [parameter name] parameter.

## Severity
**Priority:** P[1/2/3/4] based on impact
**CVSS:** [Calculate at cvss.js.org]
**Reward Category:** IDOR (eligible for 2x bonus)

## Steps to Reproduce

### Prerequisites:
- Two OpenAI accounts (Account A - victim, Account B - attacker)
- Burp Suite or similar proxy tool

### Reproduction Steps:
1. Login as Account A at chat.openai.com
2. [Create the vulnerable resource - conversation/GPT/etc]
3. Note the resource ID: `{id}`
4. Logout and login as Account B
5. Send the following request:

```http
GET /backend-api/[endpoint]/{id} HTTP/2
Host: chat.openai.com
Authorization: Bearer [Account_B_token]
Cookie: [Account_B_cookies]
```

6. Observe: Account B receives Account A's data

### Expected Behavior:
- HTTP 403 Forbidden or 404 Not Found
- Error message indicating unauthorized access

### Actual Behavior:
- HTTP 200 OK
- Full access to Account A's resource
- No authorization check performed

## Proof of Concept

[Attach screenshots showing:]
1. Account A creating/owning the resource
2. The resource ID in URL or request
3. Account B's request to access the resource
4. Account B successfully accessing Account A's data

[Attach video if possible]

## Impact

### Technical Impact:
- Unauthorized access to user conversations/data
- Privacy violation across all platform users
- No authentication/authorization check on endpoint

### Business Impact:
- GDPR compliance violation (Article 32 - Security)
- User privacy breach affecting [X] million users
- Potential for data harvesting at scale
- Reputation and trust damage

### Attack Scenarios:
1. **Mass Data Harvesting:** Attacker enumerates IDs to access thousands of conversations
2. **Targeted Attack:** Attacker discovers specific user's ID and accesses their private data
3. **Corporate Espionage:** Attacker accesses organization's API keys/usage patterns

## Affected Components
- Endpoint: [specific endpoint]
- Parameter: [parameter name]
- Authentication: Required (but authorization check missing)
- Rate Limiting: [Observed/Not observed]

## Recommendation

### Immediate Fix:
```python
# Add authorization check before returning data
def get_resource(resource_id):
    resource = db.get(resource_id)

    # Add this check:
    if resource.user_id != current_user.id:
        raise AuthorizationError("Access denied")

    return resource
```

### Additional Mitigations:
1. Implement proper authorization checks on ALL endpoints accessing user resources
2. Use UUIDs instead of sequential IDs to prevent enumeration
3. Add rate limiting on resource access endpoints
4. Log unauthorized access attempts for monitoring
5. Conduct security audit of all similar endpoints

## Timeline
- **Discovery Date:** November 10, 2025
- **Reported Date:** November 10, 2025
- **Vendor Response:** [Pending]

## Reporter
Dylan Baker
Bugcrowd Researcher

---
*This report is submitted as part of OpenAI's Bug Bounty Program on Bugcrowd*
*Report qualifies for IDOR 2x bonus (March 26 - April 30, 2025)*
```

---

## ✅ HUNTING CHECKLIST

### Pre-Hunt Setup:
- [ ] Logged into Bugcrowd
- [ ] Scope verified and understood
- [ ] Out-of-scope boundaries clear
- [ ] Account A created
- [ ] Account B created
- [ ] Burp Suite started on laptop
- [ ] Browser configured with Burp proxy
- [ ] SSL certificate installed

### Account A Baseline:
- [ ] Started 3 conversations
- [ ] Created shared conversation link
- [ ] Noted all resource IDs
- [ ] Visited API dashboard
- [ ] Created API key (if possible)

### Traffic Capture:
- [ ] Captured conversation requests
- [ ] Captured share link requests
- [ ] Captured API/dashboard requests
- [ ] Identified authorization headers
- [ ] Documented ID formats

### IDOR Testing:
- [ ] Tested conversation access (GET)
- [ ] Tested conversation modification (POST/PUT)
- [ ] Tested conversation deletion (DELETE)
- [ ] Tested shared link enumeration
- [ ] Tested API key access
- [ ] Tested organization access
- [ ] Tested custom GPT access (if Plus)
- [ ] Tested parameter fuzzing
- [ ] Tested authorization bypass

### Documentation:
- [ ] Screenshots collected
- [ ] HTTP requests saved
- [ ] HTTP responses saved
- [ ] Impact assessed
- [ ] CVSS calculated
- [ ] Report drafted
- [ ] Report reviewed for clarity

### Submission:
- [ ] Report submitted via Bugcrowd
- [ ] Submission number noted
- [ ] Follow-up plan established

---

## 🎯 SUCCESS METRICS

**Conservative Goal:** Find 1 valid IDOR → $1,000 - $5,000
**Realistic Goal:** Find 1 high-impact IDOR → $5,000 - $10,000
**Stretch Goal:** Find critical IDOR chain → $10,000 - $13,000

**Time Investment:** 2-4 hours of focused testing
**Expected Validation:** 6 days average
**Average Payout:** $776.97 (but we're hunting IDORs with 2x bonus!)

---

## 📞 IMPORTANT CONTACTS

**Bugcrowd Support:** support@bugcrowd.com
**Testing Issues:** Create ticket via Bugcrowd Support
**OpenAI Security:** disclosure@openai.com (for special cases)

---

## ⚠️ IMPORTANT REMINDERS

1. **DO NOT:**
   - Test model safety issues
   - Test prompt injection
   - Test Python sandbox
   - Brute force APIs
   - Test other people's plugins
   - Access more data than needed for PoC

2. **DO:**
   - Follow rules of engagement
   - Stop if you find data
   - Report immediately
   - Keep details confidential
   - Act in good faith

3. **ACCOUNT SAFETY:**
   - Use @bugcrowdninja.com email preferred
   - Don't abuse services
   - If rate-limited, wait it out
   - If banned, contact support@bugcrowd.com

---

## 🚀 LET'S HUNT!

**Session Start Time:** _________________
**Accounts Created:** ✓ Account A | ✓ Account B
**Burp Suite Status:** [ ] Running
**First Resource ID Found:** _________________
**First Test Result:** _________________

---

**REMEMBER:** We're looking for unauthorized access, not creative model outputs. Focus on reading/modifying data you shouldn't have access to!

**GOOD LUCK! 🎯**
