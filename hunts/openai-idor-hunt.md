# OpenAI IDOR Hunt - Live Session
**Date:** November 10, 2025
**Target:** OpenAI (Bugcrowd)
**Focus:** IDOR/Access Control (PROMOTION: $400-$13,000)
**Deadline:** April 30, 2025

---

## 🎯 Attack Surface (ChatGPT/API)

### High-Value IDOR Targets:

#### 1. **ChatGPT Conversations**
- Accessing other users' conversations
- Reading shared conversation links
- Modifying/deleting others' chats

**Test URLs:**
```
https://chatgpt.com/c/{conversation_id}
https://api.openai.com/v1/conversations/{id}
GET /backend-api/conversation/{id}
```

#### 2. **API Keys & Organizations**
- Accessing other org's API keys
- Reading usage/billing of other orgs
- Modifying team members

**Test URLs:**
```
https://platform.openai.com/api-keys
https://api.openai.com/v1/organizations/{org_id}
GET /dashboard/organizations/{id}/api-keys
GET /dashboard/billing
```

#### 3. **Shared Links**
- Accessing conversations shared via link
- Bypassing "anyone with link" restrictions
- Enumerating conversation IDs

**Test:**
```
https://chat.openai.com/share/{share_id}
Try incrementing share_id
Try predictable patterns
```

#### 4. **Custom GPTs**
- Accessing private custom GPTs
- Reading configuration/instructions
- Modifying others' GPTs

**Test:**
```
https://chat.openai.com/g/{gpt_id}
GET /backend-api/gpts/{id}
```

#### 5. **Team/Workspace Features**
- Accessing other teams' data
- Reading team member info
- Modifying workspace settings

---

## 🔧 Testing Methodology

### Phase 1: Account Setup (10 min)
```bash
# Create 2 accounts:
Account A: your_email@gmail.com (victim)
Account B: your_email+test@gmail.com (attacker)

# Create content with Account A:
- Start a conversation
- Create a custom GPT (if possible)
- Generate API key
- Create/join organization
```

### Phase 2: Capture Requests (20 min)
```bash
# Start Burp Suite on laptop
ssh dylanslaptop@100.109.124.84
burpsuite &

# Configure browser proxy
# Browse ChatGPT with Account A
# Look for endpoints with IDs
```

### Phase 3: IDOR Testing (30 min)
```
For each endpoint with an ID:

1. Note the ID from Account A
2. Switch to Account B
3. Try to access Account A's resource using the ID
4. Check if you can:
   - Read data
   - Modify data
   - Delete data
```

### Phase 4: Parameter Testing
```
Test variations:
- user_id
- conversation_id
- organization_id
- api_key_id
- gpt_id
- share_id

Try:
- Sequential IDs (1, 2, 3...)
- UUID variations
- Base64 encoded IDs
- Changing "me" to actual user ID
```

---

## 🎯 Specific Test Cases

### Test Case 1: Conversation Access
```
# Logged in as Account A
GET /backend-api/conversation/{conversation_a_id}
Response: 200 OK (your data)

# Logged in as Account B
GET /backend-api/conversation/{conversation_a_id}
Expected: 403 Forbidden
Bug if: 200 OK with Account A's data
```

### Test Case 2: API Key Enumeration
```
# Get your API key details
GET /v1/api-keys/{your_key_id}
Response: Shows your key info

# Try another user's key_id (increment/guess)
GET /v1/api-keys/{other_key_id}
Expected: 403/404
Bug if: Shows other user's key details
```

### Test Case 3: Organization Billing
```
# Your org billing
GET /dashboard/organizations/{your_org_id}/billing
Response: Your billing data

# Try another org_id
GET /dashboard/organizations/{other_org_id}/billing
Expected: 403
Bug if: Shows other org's billing
```

### Test Case 4: Shared Conversation Links
```
# Account A creates shared link
https://chat.openai.com/share/abc123

# Test if changing share ID reveals other convos
https://chat.openai.com/share/abc124
https://chat.openai.com/share/abc122

# Test if removing share permissions still allows access
```

---

## 📊 Impact Assessment

**For Each Finding, Document:**
- **Access Level:** What can you read/modify/delete?
- **Data Exposed:** Personal info, API keys, billing, conversations?
- **User Impact:** How many users affected?
- **Privilege Level:** Regular user → admin? User → user?

**CVSS Scoring:**
- Reading sensitive data: Medium ($2,000-$5,000)
- Modifying other users' data: High ($5,000-$10,000)
- Accessing billing/API keys: High-Critical ($10,000-$13,000)

---

## 🚨 Real-Time Notes

### Testing Session:
**Start Time:**
**Scope Verified:**
**Accounts Created:**

### Findings:
```
Finding #1:
- Endpoint:
- Request:
- Response:
- Impact:
- Severity:
```

---

## 📝 Report Template (When Found)

```markdown
# IDOR in [Feature Name] - Unauthorized Access to [Data Type]

## Summary
An Insecure Direct Object Reference (IDOR) vulnerability exists in [endpoint], allowing an authenticated attacker to access/modify other users' [resource type] by manipulating the [parameter name] parameter.

## Steps to Reproduce
1. Login as Account A (victim)
2. [Action that creates resource]
3. Note the [resource_id]: `abc123`
4. Logout and login as Account B (attacker)
5. Send request: `GET /api/endpoint/abc123`
6. Observe: Account B can access Account A's data

## Proof of Concept
[Screenshots + HTTP requests]

## Impact
- Attacker can read/modify sensitive user data
- Affects all users on the platform
- No rate limiting observed on endpoint
- CVSS Score: X.X (High)

## Recommendation
- Implement authorization checks on [endpoint]
- Verify user ownership before returning data
- Use UUIDs instead of sequential IDs
```

---

## ✅ Checklist

- [ ] 2 accounts created
- [ ] Burp Suite configured
- [ ] Scope boundaries understood
- [ ] Baseline functionality documented
- [ ] IDOR tests on conversations
- [ ] IDOR tests on API keys
- [ ] IDOR tests on organizations
- [ ] IDOR tests on custom GPTs
- [ ] IDOR tests on shared links
- [ ] Findings documented with PoC
- [ ] Report drafted and reviewed
- [ ] Submission via Bugcrowd

---

**LET'S FIND THAT BUG! 🎯**
