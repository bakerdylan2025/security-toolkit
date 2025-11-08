# Integration Guide - Connecting All AI Platforms

## Overview

This toolkit integrates 5 AI platforms working as a team:
1. **Termux Claude** (your phone)
2. **Termux Gemini** (your phone)
3. **Kali Claude CLI** (your laptop)
4. **Kali Gemini CLI** (your laptop)
5. **Claude Web** (browser)

## Integration Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    YOUR PHONE (Termux)                  │
│  ┌──────────────┐              ┌──────────────┐        │
│  │ Claude CLI   │              │ Gemini CLI   │        │
│  │ (Local AI)   │              │ (Local AI)   │        │
│  └──────┬───────┘              └──────┬───────┘        │
│         │                             │                 │
│         └─────────────┬───────────────┘                │
│                       │                                 │
│                  bb-hunt script                         │
│                       │                                 │
└───────────────────────┼─────────────────────────────────┘
                        │
                   SSH Tunnel
                        │
┌───────────────────────▼─────────────────────────────────┐
│              YOUR LAPTOP (Kali Linux)                   │
│  ┌──────────────┐              ┌──────────────┐        │
│  │ Claude CLI   │              │ Gemini CLI   │        │
│  │ + 300 Tools  │              │ + 300 Tools  │        │
│  └──────────────┘              └──────────────┘        │
│                                                          │
│  Tools: nmap, nuclei, subfinder, httpx, sqlmap, etc.   │
└──────────────────────────────────────────────────────────┘
                        │
                        │ (You manually prepare package)
                        ▼
┌─────────────────────────────────────────────────────────┐
│                   Claude Web (Browser)                  │
│  - Upload analysis packages                             │
│  - Visual evidence review                               │
│  - Complex multi-turn conversations                     │
│  - Final report polishing                               │
└─────────────────────────────────────────────────────────┘
```

## 1. Termux AI Integration (Local)

### Installing Claude CLI on Termux

```bash
# Option 1: NPM (if you have Node.js)
pkg install nodejs
npm install -g @anthropic/claude-cli

# Configure with API key
claude configure
# Enter your API key when prompted
```

### Installing Gemini CLI on Termux

```bash
# Install Python
pkg install python

# Install Gemini CLI
pip install google-generativeai

# Configure with API key
export GEMINI_API_KEY="your-api-key-here"
echo 'export GEMINI_API_KEY="your-api-key"' >> ~/.bashrc
```

### Testing Local AI

```bash
# Test Claude
echo "Is this XSS payload valid: <script>alert(1)</script>" | claude

# Test Gemini
echo "Analyze this subdomain list for interesting targets" | gemini
```

### How bb-hunt Uses Local AI

When you run `./bb-hunt hunt target.com --ai-team local`:

```bash
# Behind the scenes:
# 1. Collect scan results
cat scans/results.txt > /tmp/analysis.txt

# 2. Send to Claude for analysis
cat /tmp/analysis.txt | claude "Analyze for vulnerabilities" > ai-outputs/claude.md

# 3. Send to Gemini for validation
cat /tmp/analysis.txt | gemini "Validate findings" > ai-outputs/gemini.md

# 4. Scripts merge both analyses
```

## 2. Kali AI Integration (Remote via SSH)

### Setting Up SSH Connection

**On Kali (Laptop):**
```bash
# Ensure SSH server is running
sudo systemctl start ssh
sudo systemctl enable ssh

# Check SSH is listening
sudo ss -tlnp | grep :22
```

**On Termux (Phone):**
```bash
# Install SSH client
pkg install openssh

# Generate SSH key (if you don't have one)
ssh-keygen -t rsa -b 4096

# Copy key to Kali
ssh-copy-id kali@YOUR_KALI_IP
# Enter password when prompted

# Test connection
ssh kali@YOUR_KALI_IP "echo 'Connection successful!'"
```

### Installing Claude CLI on Kali

```bash
# SSH into Kali
ssh kali@YOUR_KALI_IP

# Install Node.js
sudo apt install -y nodejs npm

# Install Claude CLI
sudo npm install -g @anthropic/claude-cli

# Configure
claude-cli configure
# Enter API key
```

### Installing Gemini CLI on Kali

```bash
# On Kali
pip install google-generativeai

# Add to .bashrc
echo 'export GEMINI_API_KEY="your-key"' >> ~/.bashrc
source ~/.bashrc
```

### How bb-hunt Uses Kali AI

When you run `./bb-hunt hunt target.com --ai-team remote`:

```bash
# Behind the scenes:

# 1. Execute tool on Kali
ssh kali@kali.local "nmap -sV target.com" > scan.txt

# 2. Send results to Kali Claude for analysis
ssh kali@kali.local "claude-cli 'Analyze nmap results'" < scan.txt > ai-outputs/kali-claude.md

# 3. Alternative analysis with Kali Gemini
ssh kali@kali.local "gemini-cli 'Suggest exploitation'" < scan.txt > ai-outputs/kali-gemini.md
```

### Advanced: Tool + AI in One Command

```bash
# Run tool and analyze in one SSH session
ssh kali@kali.local "nuclei -u target.com | claude-cli 'Identify critical vulnerabilities'"
```

## 3. Claude Web Integration

Claude Web doesn't have API access from scripts, so integration is semi-manual:

### Preparation Script Creates Package

When you run with `--web-prep`:

```bash
./bb-hunt hunt target.com --ai-team full
```

**Script creates:** `hunts/target_*/claude-web-package/`

Contains:
```
claude-web-package/
├── ANALYSIS_SUMMARY.md      ← Start here
├── raw-data/                ← All scan results
├── ai-analysis/             ← What other AIs found
├── evidence/                ← Screenshots, logs
└── PROMPT.txt              ← Copy-paste this to Claude Web
```

### Using Claude Web

**Step 1: Upload Package**
1. Go to claude.ai
2. Create new Project or chat
3. Upload entire `claude-web-package` folder

**Step 2: Use Prepared Prompt**
```bash
cat claude-web-package/PROMPT.txt
```

Copy the prompt and paste into Claude Web:
```
I've uploaded a complete bug bounty analysis package. Please:

1. Review all scan results in /raw-data/
2. Analyze findings from other AIs in /ai-analysis/
3. Review evidence in /evidence/
4. Generate a comprehensive HackerOne-ready report

Focus on:
- Validating exploitability
- Creating detailed POC steps
- Impact analysis for bug bounty submission
- Professional report formatting
```

**Step 3: Download Result**
- Claude Web generates polished report
- Copy to `reports/claude-web-final.md`
- Use this for submission

## 4. Full Integration Workflow Example

### Scenario: Finding and Reporting XSS

**Phase 1: Reconnaissance (Termux + Kali)**
```bash
./bb-hunt hunt target.com --ai-team full
```

What happens:
1. **Kali runs tools**: subfinder, httpx, nuclei
2. **Termux Gemini** (quick): "Which subdomains look interesting?"
3. **Kali Claude** (deep): "Analyze technologies and suggest attack vectors"
4. **Termux Claude** (synthesis): Merge findings, prioritize targets

**Phase 2: Exploitation (Kali + All AIs)**
```bash
# Script automatically runs:
# 1. Kali executes: nuclei -t xss/ -u priority-targets.txt
# 2. Sends results to all AIs in parallel
```

- **Kali Claude**: "Generate XSS payloads for these contexts"
- **Kali Gemini**: "Validate which findings are exploitable"
- **Termux Claude**: "Create POC script"
- **Termux Gemini**: "Quick check: is this actually XSS or false positive?"

**Phase 3: Evidence (Automated)**
```bash
# Scripts collect:
# - HTTP requests/responses
# - Screenshots (if you add screenshot tool)
# - Payload execution logs
```

**Phase 4: Reporting (All AIs + Web)**
```bash
# Automated reports from each AI:
./automation/scripts/report-generator.sh \
  --platform hackerone \
  --findings findings/xss.txt \
  --ai-team full
```

Generates:
- `reports/termux-claude-report.md` (fast, good)
- `reports/kali-claude-report.md` (detailed, technical)
- `reports/merged-report.md` (best of both)
- `claude-web-package/` (for final polish)

**Phase 5: Claude Web Polish**
1. Upload `claude-web-package/`
2. "Polish this report for HackerOne submission"
3. Get perfectly formatted final report

**Phase 6: Validation**
```bash
./bb-hunt validate reports/final-report.md
```

AI checks:
- All required sections present?
- Technical details complete?
- POC reproducible?
- Impact clearly stated?

## 5. Practical Integration Commands

### Quick Reference

**Local Analysis (Phone Only)**
```bash
# Use Termux Claude
cat scan.txt | claude "Analyze for SQL injection"

# Use Termux Gemini
cat subdomains.txt | gemini "Find admin/api/dev subdomains"
```

**Remote Analysis (Kali)**
```bash
# Run tool on Kali, analyze locally
ssh kali@kali.local "nmap target.com" | claude "Suggest exploitation"

# Run tool AND analyze on Kali
ssh kali@kali.local "sqlmap -u target.com --batch | claude-cli 'Summarize findings'"
```

**Combined Power**
```bash
# bb-hunt does this automatically:
# 1. Kali runs 5 tools in parallel
# 2. Each result goes to 2 AIs (Claude + Gemini)
# 3. Total: 10 analyses in parallel
# 4. Merge into final report
```

## 6. API Keys Management

### Secure Storage

**On Termux:**
```bash
# Create secure config
mkdir -p ~/.config/bb-toolkit
chmod 700 ~/.config/bb-toolkit

# Store keys
cat > ~/.config/bb-toolkit/api-keys.conf << 'EOF'
export ANTHROPIC_API_KEY="sk-ant-..."
export GEMINI_API_KEY="..."
EOF

chmod 600 ~/.config/bb-toolkit/api-keys.conf

# Load on startup
echo 'source ~/.config/bb-toolkit/api-keys.conf' >> ~/.bashrc
```

**On Kali:**
```bash
# Same process
mkdir -p ~/.config/bb-toolkit
# Add keys
# Load in .bashrc
```

### API Key Priority

Scripts check in order:
1. Environment variables
2. Config files
3. Tool-specific configs (claude configure, etc.)

## 7. Network Considerations

### SSH Over Mobile Network

If Kali is on home network and you're mobile:

**Option 1: Tailscale (Recommended)**
```bash
# On both Termux and Kali
# Install Tailscale for secure mesh VPN
# Access Kali from anywhere via 100.x.x.x address
```

**Option 2: Dynamic DNS + Port Forward**
```bash
# Set up DDNS on router
# Forward port 22 to Kali
# SSH using: ssh kali@yourdomain.ddns.net
```

**Option 3: Reverse SSH Tunnel**
```bash
# From Kali, create persistent tunnel to VPS
# Connect from Termux via VPS
```

### Token Usage Optimization

**Route by Complexity:**
```bash
# Simple = Gemini (cheaper)
"Is this valid XSS?" → Gemini

# Complex = Claude (better)
"Generate complete exploitation chain" → Claude

# Tool-heavy = Kali AI (direct access)
"Run sqlmap and analyze" → Kali Claude
```

## 8. Troubleshooting Integration

### SSH Connection Failed
```bash
# Test network
ping YOUR_KALI_IP

# Test SSH port
nc -zv YOUR_KALI_IP 22

# Verbose SSH
ssh -vvv kali@YOUR_KALI_IP
```

### AI Command Not Found
```bash
# Check installation
command -v claude
command -v gemini

# Check PATH
echo $PATH

# Reinstall if needed
npm install -g @anthropic/claude-cli
```

### API Key Issues
```bash
# Check if loaded
echo $ANTHROPIC_API_KEY
echo $GEMINI_API_KEY

# Reload config
source ~/.bashrc
source ~/.config/bb-toolkit/api-keys.conf
```

### Scripts Can't Execute on Kali
```bash
# Check SSH key permissions
chmod 600 ~/.ssh/id_rsa

# Test command execution
ssh kali@kali.local "echo 'test'"

# Check remote PATH
ssh kali@kali.local "echo \$PATH"
```

## 9. Testing Integration

### Complete Integration Test

```bash
cd ~/bugbounty-toolkit

# Test 1: Local AI
echo "test" | claude "Repeat this word" && echo "✓ Local Claude OK"
echo "test" | gemini "Repeat this word" && echo "✓ Local Gemini OK"

# Test 2: SSH to Kali
ssh kali@kali.local "hostname" && echo "✓ Kali SSH OK"

# Test 3: Remote AI
ssh kali@kali.local "echo 'test' | claude-cli 'Repeat'" && echo "✓ Kali Claude OK"
ssh kali@kali.local "echo 'test' | gemini-cli 'Repeat'" && echo "✓ Kali Gemini OK"

# Test 4: Full workflow
./bb-hunt status
```

### Expected Output
```
✓ Local Claude OK
✓ Local Gemini OK
✓ Kali SSH OK
✓ Kali Claude OK
✓ Kali Gemini OK

AI Team Status:
✓ Termux Claude available
✓ Termux Gemini available
✓ Kali connection OK
✓ Kali Claude available
✓ Kali Gemini available

AI Team Mode: full
Status: Ready for hunting! 🎯
```

## 10. Real-World Usage Pattern

```bash
# Morning: Quick recon on phone while commuting
./bb-hunt recon target.com --ai-team local
git commit -am "Morning recon" && git push

# Afternoon: Deep analysis on laptop at home
git pull
./bb-hunt scan hunts/target_*/ai-outputs/priority.txt --ai-team remote
git commit -am "Deep scans" && git push

# Evening: Report writing with all AIs
git pull
./bb-hunt report findings.txt --ai-team full --web-prep

# Upload to Claude Web for final polish
# Submit to HackerOne
# 💰
```

---

**Bottom Line:**
- **Termux AIs** = Fast, mobile, always available
- **Kali AIs** = Powerful, tool integration, deep analysis
- **Claude Web** = Final polish, visual analysis, complex reasoning
- **Together** = Complete automation, valid reports

All integrations happen automatically when you use `./bb-hunt` - just configure once with `./setup.sh` and go! 🚀
