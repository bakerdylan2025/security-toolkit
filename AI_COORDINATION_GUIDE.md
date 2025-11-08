# AI CLI Coordination Guide

## How to Give Context to Your AI Team

Your AI CLIs need **context** to help with bug bounty hunting. Here's how to feed them information and coordinate their work.

---

## 🎯 Core Concept

**You are the orchestrator** using Claude Web UI (me!) to coordinate:
- Claude CLI (Termux phone)
- Gemini CLI (Termux phone)
- Claude CLI (Kali laptop)
- Gemini CLI (Kali laptop)

---

## 📝 What Information to Give Each AI

### For Recon Analysis

```bash
# On Termux - Give subdomain list to Claude
cat recon/example.com/subdomains_all.txt | claude "
You are a bug bounty hunter. Analyze this subdomain list for interesting targets.

Look for:
- Development/staging environments (dev., staging., test.)
- Admin panels (admin., panel., dashboard.)
- API endpoints (api., api-v2., rest.)
- Legacy systems (old., legacy., deprecated.)

Rank the top 5 most interesting subdomains and explain why.
Format as: Domain | Priority | Reason
"

# Or use Gemini for quick filtering
cat recon/example.com/subdomains_all.txt | python3 tools/gemini-cli.py "
List only subdomains that might have vulnerabilities (dev, admin, api, staging, test).
One per line, no explanation.
"
```

### For Scan Results

```bash
# Give nmap results to Claude for analysis
cat scans/nmap_results.txt | claude "
You are a penetration tester. Analyze this nmap scan.

Identify:
1. Interesting ports (not just 80/443)
2. Outdated service versions
3. Potential attack vectors
4. Services that shouldn't be public

Format findings as a prioritized list.
"
```

### For Vulnerability Validation

```bash
# Validate potential SQLi with Gemini (quick yes/no)
echo "URL: https://example.com/user?id=1
Error: 'You have an error in your SQL syntax'" | \
python3 tools/gemini-cli.py "Is this a SQL injection? Answer: Yes/No and confidence level."

# Then deep analysis with Claude
echo "URL: https://example.com/user?id=1
Error: 'You have an error in your SQL syntax'
Response time: 5 seconds
Original response time: 0.1 seconds" | \
claude "Analyze this potential SQL injection. Suggest:
1. Payload to confirm (safe, non-destructive)
2. Expected response
3. Impact assessment
4. Steps for POC"
```

---

## 🔄 Multi-AI Workflow Patterns

### Pattern 1: Filter → Analyze

```bash
# Step 1: Gemini filters (fast, free)
cat findings.txt | python3 tools/gemini-cli.py "
Extract only lines containing: sql, xss, rce, ssrf, idor
" > filtered.txt

# Step 2: Claude analyzes (deep, paid)
cat filtered.txt | claude "
Analyze these potential vulnerabilities. For each:
1. Severity (Critical/High/Medium/Low)
2. Exploitability (Easy/Medium/Hard)
3. Recommended next step
"
```

### Pattern 2: Parallel Validation

```bash
# Run both AIs simultaneously, compare results
cat payload.txt | claude "Is this XSS payload valid?" > claude-opinion.txt &
cat payload.txt | python3 tools/gemini-cli.py "Is this XSS payload valid?" > gemini-opinion.txt &

wait

# Compare
echo "Claude says:" && cat claude-opinion.txt
echo "Gemini says:" && cat gemini-opinion.txt
```

### Pattern 3: Staged Analysis

```bash
# Stage 1: Quick triage (Gemini)
for url in $(cat live-hosts.txt); do
    echo "Testing: $url"
    curl -s "$url" | python3 tools/gemini-cli.py "Does this page have a login form? Yes/No only"
done > pages-with-login.txt

# Stage 2: Deep analysis (Claude)
cat pages-with-login.txt | claude "
For each login page, identify:
1. Form fields
2. Authentication method
3. Potential bypasses (SQL injection, NoSQL injection, etc.)
4. Rate limiting presence
"
```

---

## 🚀 Kali + Termux Coordination

### Using Remote Kali AI

```bash
# On Termux - send target to Kali for heavy scanning
./tools/kali-helper.sh upload targets.txt

# On Kali (via SSH) - run nuclei and analyze with Kali Claude
ssh kali@192.168.1.100 "
  nuclei -l /home/kali/bugbounty-uploads/targets.txt -silent | \
  claude 'Summarize these nuclei findings. Highlight: critical and high severity only.'
"

# Results come back to Termux automatically
```

### Full Team Coordination Example

```bash
# You (Claude Web) orchestrate this workflow:

# 1. Termux Gemini - Quick validation
cat findings.txt | python3 tools/gemini-cli.py "
Which findings are false positives? List line numbers only.
" > false-positives.txt

# 2. Termux Claude - Filter real findings
grep -v -f false-positives.txt findings.txt > real-findings.txt

# 3. Send to Kali for deep scan
./tools/kali-helper.sh upload real-findings.txt

# 4. Kali Gemini - Quick categorization
ssh kali@192.168.1.100 "
  cat /home/kali/bugbounty-uploads/real-findings.txt | \
  gemini-cli 'Categorize by type: XSS, SQLi, SSRF, etc. One category per line.'
" > categories.txt

# 5. Kali Claude - Generate POCs
ssh kali@192.168.1.100 "
  cat /home/kali/bugbounty-uploads/real-findings.txt | \
  claude 'Generate proof-of-concept code for each vulnerability. Include curl commands.'
" > pocs.txt

# 6. Back to you (Claude Web) - final report generation
# Upload findings + pocs to Claude Web
# You write the final HackerOne/Bugcrowd report
```

---

## 💡 Smart Prompting for Bug Bounty

### Generic Template

```
You are a [role: bug bounty hunter/penetration tester/security researcher]

Task: [what to do]

Context:
- Target: [domain/URL]
- Finding: [what you found]
- Evidence: [scan results/responses]

Output format: [how you want the response]

Constraints:
- Only non-destructive tests
- Follow responsible disclosure
- Prioritize by severity
```

### Example: Report Writing

```bash
cat > report-data.txt <<EOF
Target: example.com
Vulnerability: SQL Injection in user parameter
URL: https://example.com/profile?user=1
Payload: 1' OR '1'='1
Response: All user records displayed
Impact: Full database disclosure
EOF

cat report-data.txt | claude "
You are a professional security researcher writing a HackerOne report.

Using this information, write a complete bug report including:
1. Title (clear, specific)
2. Summary (2-3 sentences)
3. Steps to Reproduce (detailed, numbered)
4. Impact (business impact, not just technical)
5. Proof of Concept (code/screenshots)
6. Remediation (how to fix)

Use professional tone. Follow HackerOne guidelines.
"
```

---

## 🎪 Advanced: Multi-Turn Conversations

### Save Context Between Commands

```bash
# Create context file
cat > context.md <<EOF
# Hunt: example.com
## Phase: Reconnaissance

Target scope:
- *.example.com
- example.com
- api.example.com

Findings so far:
- 150 subdomains discovered
- 45 live hosts
- 12 have open admin ports

Current task: Analyze which hosts are highest priority for scanning
EOF

# Use context with Claude
cat context.md targets.txt | claude "
Given the hunt context above and this list of targets,
rank the top 10 most promising targets for vulnerability scanning.
"

# Update context with results
echo "## Top Targets" >> context.md
echo "[Claude's response here]" >> context.md
```

---

## 🔍 Real-World Example Workflow

```bash
#!/bin/bash
# Full multi-AI hunt workflow

TARGET="example.com"

echo "[1/5] Recon with Python"
python3 tools/recon-helper.py subdomain $TARGET tools/wordlists/subdomains.txt > subs.txt

echo "[2/5] Filter with Gemini"
cat subs.txt | python3 tools/gemini-cli.py "
Remove these boring subdomains: mail, webmail, autodiscover, www.
List remaining, one per line.
" > interesting-subs.txt

echo "[3/5] Probe with Python"
python3 tools/recon-helper.py probe interesting-subs.txt > live.txt

echo "[4/5] Analyze with Claude"
cat live.txt | claude "
You're hunting bugs on $TARGET.

These hosts are live. Suggest:
1. Which 5 to scan first (rank by likelihood of bugs)
2. What to test on each (SQLi, XSS, IDOR, etc.)
3. Any immediate red flags

Format as action plan.
" > action-plan.txt

echo "[5/5] Send action plan to you (human)"
cat action-plan.txt

# Now you manually test based on Claude's recommendations
```

---

## 🎓 Key Principles

1. **Gemini for filtering/quick tasks** (saves money)
2. **Claude for analysis/writing** (better quality)
3. **Kali for heavy computation** (more power)
4. **Termux for coordination** (you're mobile)
5. **You (human) for final validation** (AIs can be wrong)

---

## 📦 Pre-Built Commands

Save these to `~/.bashrc` for quick access:

```bash
# Quick Claude analysis
alias analyze-urls='claude "Analyze these URLs for potential vulnerabilities. List any with query parameters, especially numeric IDs."'

# Quick Gemini filter
alias gemini-filter='python3 ~/bugbounty-toolkit/tools/gemini-cli.py'

# Remote Kali scan
alias kali-scan='ssh kali@192.168.1.100'

# Format for reporting
alias format-report='claude "Format this as a HackerOne report with all required sections"'
```

Usage:
```bash
cat urls.txt | analyze-urls
echo "Is this XSS?" | gemini-filter
```

---

## Next Steps

1. ✅ Read this guide
2. ✅ Try the examples with your CLIs
3. ✅ Create your own workflow scripts
4. 🎯 Start hunting!

The AI CLIs are your **research assistants**. You coordinate them to work together efficiently.
