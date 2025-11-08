# Claude CLI Guide

## ✅ Installation Status

Claude CLI is **already installed** and configured!
- Version: 2.0.36 (Claude Code)
- Location: `/usr/bin/claude`

---

## 🚀 Basic Usage

### Quick Query (Print Mode)
```bash
claude -p "Your question here"
```

### Pipe Input
```bash
echo "Analyze this text" | claude -p
cat findings.txt | claude -p "Summarize vulnerabilities"
```

### Interactive Mode
```bash
claude
# Starts a conversation session
```

---

## 🎯 Bug Bounty Examples

### Analyze Scan Results
```bash
cat nmap_results.txt | claude -p "Identify interesting ports and services"
```

### Validate Findings
```bash
echo "Error: SQL syntax error at position 1" | claude -p "Is this SQL injection? Explain."
```

### Generate POC
```bash
claude -p "Generate a safe POC for XSS in a search parameter. Use curl."
```

### Analyze Subdomains
```bash
cat subdomains.txt | claude -p "Which subdomains are most interesting for bug bounty? Rank top 5."
```

---

## 💡 Claude vs Gemini - When to Use Which?

| Task | Use | Why |
|------|-----|-----|
| Quick yes/no | Gemini | Faster, free |
| Deep analysis | Claude | Better quality |
| Code review | Claude | More accurate |
| Report writing | Claude | Better writing |
| Filtering lists | Gemini | Faster, cheaper |
| POC generation | Claude | More reliable |

---

## 🔄 Using Both Together

### Pattern 1: Filter → Analyze
```bash
# Step 1: Gemini filters (fast)
cat findings.txt | gemini "List only SQL injection findings" > sqli.txt

# Step 2: Claude analyzes (deep)
cat sqli.txt | claude -p "For each SQLi, rate severity and suggest POC"
```

### Pattern 2: Parallel Validation
```bash
# Ask both, compare answers
cat payload.txt | claude -p "Is this valid?" > claude-answer.txt &
cat payload.txt | gemini "Is this valid?" > gemini-answer.txt &
wait
diff claude-answer.txt gemini-answer.txt
```

### Pattern 3: Quality Check
```bash
# Gemini drafts (free)
cat data.txt | gemini "Write a short summary" > draft.txt

# Claude polishes (quality)
cat draft.txt | claude -p "Improve this summary for a HackerOne report"
```

---

## 🛠️ Helpful Shortcuts

Already configured for you in `~/.bashrc`:

### Quick Claude Query
```bash
claude-quick "Your question"
# Same as: claude -p "Your question"
```

### Analyze File
```bash
claude-analyze findings.txt
# Automatically asks Claude to find security issues
```

### Validate Something
```bash
claude-validate "Is this a vulnerability?"
```

---

## 🎪 Real Workflow Example

```bash
#!/bin/bash
# Full bug hunting workflow with both AIs

TARGET="example.com"

# 1. Recon
python3 tools/recon-helper.py subdomain $TARGET wordlist.txt > subs.txt

# 2. Gemini: Quick filter
cat subs.txt | gemini "List only: admin, api, dev, staging subdomains" > targets.txt

# 3. Probe live hosts
python3 tools/recon-helper.py probe targets.txt > live.txt

# 4. Claude: Deep analysis
cat live.txt | claude -p "
You're a bug bounty hunter analyzing $TARGET.

For these live hosts:
1. Which look most vulnerable?
2. What should I test on each?
3. Any immediate red flags?

Format as actionable todo list.
" > action-plan.txt

# 5. Execute plan (manual)
cat action-plan.txt
```

---

## 📊 Output Formats

### Text (Default)
```bash
claude -p "Question" --output-format text
```

### JSON (for scripting)
```bash
claude -p "Question" --output-format json
```

### Streaming JSON
```bash
claude -p "Question" --output-format stream-json
```

---

## 🔐 API Usage

Claude CLI uses your existing Claude Code authentication.
- No additional API key needed
- Same account as this chat
- Usage counts toward your Claude subscription

---

## ⚡ Tips & Tricks

### 1. Use Gemini for bulk tasks (save Claude credits)
```bash
# Process 100 URLs with Gemini (free)
for url in $(cat urls.txt); do
    echo "$url" | gemini "Quick check: has login form?"
done
```

### 2. Use Claude for quality (better results)
```bash
# Final report writing with Claude
cat findings.txt | claude -p "Write professional HackerOne report"
```

### 3. Chain commands
```bash
# Gemini → Claude pipeline
cat data.txt | \
  gemini "Extract URLs" | \
  claude -p "Analyze these URLs for vulnerabilities"
```

---

## 🆘 Troubleshooting

### "Command not found: claude"
```bash
# Check installation
which claude
# Should show: /usr/bin/claude
```

### "Authentication error"
```bash
# Claude uses your current session
# You're already authenticated!
```

### Want pure CLI without interactive?
```bash
# Always use -p flag
claude -p "Your query"
```

---

## 🎯 Quick Reference

```bash
# Basic
claude -p "question"

# Pipe
cat file.txt | claude -p "analyze this"

# Interactive
claude

# Shortcuts
claude-quick "question"
claude-analyze file.txt
claude-validate "statement"

# Compare with Gemini
gemini "question"          # Gemini answer
claude -p "question"       # Claude answer
```

---

**Both AIs are ready to help you find bugs!** 🚀

Next: Try a real hunt with:
```bash
cd ~/bugbounty-toolkit
./bb-hunt recon example.com
```
