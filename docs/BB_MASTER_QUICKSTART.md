# BB HUNT MASTER - Quick Start Guide

## 🚀 What You Have

You now have **3 powerful bug bounty automation bots**:

### 1. **BB_HUNT_MASTER.sh** (Recommended - Simple & Powerful)
**Best for**: Quick hunts, daily use, clean workflow
```bash
# Quick scan (15-30 min)
./BB_HUNT_MASTER.sh example.com --quick

# Full scan with AI (1-4 hours)
./BB_HUNT_MASTER.sh example.com --full --ai

# Continuous hunting bot
./BB_HUNT_MASTER.sh --auto --stealth
```

### 2. **MASTER_BB_HUNTER_100.sh** (Advanced - Full Featured)
**Best for**: Deep hunts, platform-specific, advanced exploitation
```bash
# Single target hunt
./MASTER_BB_HUNTER_100.sh --target example.com --platform hackerone

# Auto-hunt with exploitation
./MASTER_BB_HUNTER_100.sh --auto-hunt --exploit --ai

# Continuous 24/7 mode
./MASTER_BB_HUNTER_100.sh --continuous --auto-submit
```

### 3. **bb-auto-hunter.sh** (Specialized - Vulnerability Testing)
**Best for**: Testing specific vulnerabilities, manual/hybrid mode
```bash
# Manual mode (guides only)
./bb-auto-hunter.sh --target example.com --mode manual

# Auto XSS testing
./bb-auto-hunter.sh --target example.com --mode auto --tests xss --speed slow

# Hybrid mode (interactive)
./bb-auto-hunter.sh --target example.com --mode hybrid
```

---

## 📋 Quick Examples

### Example 1: Quick Reconnaissance
```bash
# Fast subdomain discovery and basic scanning
./BB_HUNT_MASTER.sh hackerone.com --quick --hackerone
```
**Output**: `~/bb-results/hackerone.com/`
**Time**: 15-30 minutes

### Example 2: Full Automated Hunt with AI
```bash
# Complete workflow: recon → scan → AI → POC → report
./BB_HUNT_MASTER.sh bugcrowd.com --full --ai --exploit --bugcrowd
```
**Output**:
- Results: `~/bb-results/bugcrowd.com/`
- Report: `~/REPORTS_TO_SUBMIT/bugcrowd.com_report_*.md`
**Time**: 1-4 hours

### Example 3: Stealth Mode with Kali Offloading
```bash
# Slow, stealthy scan using Kali laptop for heavy tasks
./BB_HUNT_MASTER.sh target.com --full --stealth --kali --ai
```
**Features**:
- Slow speed (avoids detection)
- Offloads port scanning to Kali
- AI analysis enabled

### Example 4: 24/7 Continuous Hunting
```bash
# Run continuously, hunting multiple targets
./MASTER_BB_HUNTER_100.sh --continuous --stealth --ai
```
**Behavior**: Automatically selects targets, hunts, generates reports, repeat forever

---

## 🎯 Recommended Workflow

### For Beginners:
```bash
# Start with quick mode to learn
./BB_HUNT_MASTER.sh example.com --quick

# Review results in ~/bb-results/example.com/

# If looks good, run full scan
./BB_HUNT_MASTER.sh example.com --full --ai
```

### For Experienced Hunters:
```bash
# Full automated hunt with all features
./MASTER_BB_HUNTER_100.sh \
    --target example.com \
    --platform hackerone \
    --speed medium \
    --stealth \
    --ai \
    --exploit \
    --use-kali

# Review AI analysis
cat ~/bb-results/example.com/ai-analysis/*.analysis

# Review report
cat ~/REPORTS_TO_SUBMIT/example.com_report_*.md

# Submit manually or auto-submit
```

### For 24/7 Bot Operation:
```bash
# Run in background with nohup
nohup ./MASTER_BB_HUNTER_100.sh --continuous --stealth --ai &

# Or use tmux
tmux new -s bbhunt
./MASTER_BB_HUNTER_100.sh --continuous --auto-submit
# Ctrl+B, D to detach
```

---

## 🔧 Configuration

### Gemini AI Setup (Required for AI features)
```bash
# Already configured! Your Gemini API key is set
echo $GEMINI_API_KEY  # Should show your key

# Test Gemini
./bugbounty-toolkit/tools/gemini-cli.sh "Hello, are you working?"
```

### Platform API Tokens (For auto-submit)
```bash
# HackerOne
echo "your_h1_token" > ~/.h1-token

# Intigriti
export INTIGRITI_TOKEN="your_token"

# Bugcrowd
# [Not yet implemented]
```

### Kali Laptop Integration
```bash
# Test connection
ssh dylanslaptop@100.109.124.84 "echo OK"

# Use --kali flag to offload scans
./BB_HUNT_MASTER.sh example.com --full --kali
```

---

## 📊 Understanding Output

### Directory Structure:
```
~/bb-results/example.com/
├── subdomains.txt          # All discovered subdomains
├── live_hosts.txt          # Active hosts
├── ports.txt               # Port scan results
├── scans/                  # Vulnerability scan results
│   ├── xss_findings.txt
│   ├── sqli_candidates.txt
│   ├── idor_responses.txt
│   └── nuclei_findings.txt
├── ai-analysis/            # AI-analyzed results
│   └── *.analysis
├── exploits/               # POC scripts
│   └── poc_guide.txt
└── screenshots/            # Visual evidence
```

### Report Location:
```
~/REPORTS_TO_SUBMIT/example.com_report_20250115.md
```

---

## 🎪 Best Practices

### 1. Always Start with Quick Mode
```bash
./BB_HUNT_MASTER.sh target.com --quick
```
- Fast (15-30 min)
- Shows if target is worth deep hunting
- Low resource usage

### 2. Use Stealth for Production Targets
```bash
./BB_HUNT_MASTER.sh target.com --full --stealth --ai
```
- Avoids rate limiting
- Less likely to trigger WAF/IDS
- Professional approach

### 3. Let AI Validate Findings
```bash
# Always use --ai for full scans
./BB_HUNT_MASTER.sh target.com --full --ai
```
- Reduces false positives
- Suggests exploitation
- Estimates bounty value

### 4. Review Before Auto-Submit
```bash
# Never use --auto-submit until you've verified quality
# Review reports manually first:
cat ~/REPORTS_TO_SUBMIT/*.md
```

---

## 🔥 Advanced Features

### Multi-AI Consensus
```bash
# Uses both Gemini and Claude for analysis
# Already integrated in MASTER_BB_HUNTER_100.sh
./MASTER_BB_HUNTER_100.sh --target example.com --ai
```

### Platform-Specific Templates
```bash
# Generates HackerOne-formatted reports
./BB_HUNT_MASTER.sh example.com --full --hackerone

# Generates Intigriti-formatted reports
./BB_HUNT_MASTER.sh example.com --full --intigriti
```

### Auto-Exploitation
```bash
# Automatically generates working POCs
./MASTER_BB_HUNTER_100.sh --target example.com --exploit
```

---

## 🆘 Troubleshooting

### "Gemini CLI not found"
```bash
# Check if exists
ls -la ~/bugbounty-toolkit/tools/gemini-cli.sh

# Make executable
chmod +x ~/bugbounty-toolkit/tools/gemini-cli.sh
```

### "Kali laptop not reachable"
```bash
# Test connection
ping -c 3 100.109.124.84

# Test SSH
ssh dylanslaptop@100.109.124.84 "echo OK"

# If fails, use local tools only (remove --kali flag)
```

### "No subdomains found"
```bash
# Install subfinder
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest

# Or use Python helper
python3 ~/bugbounty-toolkit/tools/recon-helper.py subdomain example.com
```

---

## 🎯 Sample Commands for Different Scenarios

### Scenario 1: New HackerOne Program
```bash
./BB_HUNT_MASTER.sh newprogram.com --quick --hackerone
# If promising:
./BB_HUNT_MASTER.sh newprogram.com --full --ai --exploit --hackerone
```

### Scenario 2: Large Enterprise Target
```bash
# Use Kali for heavy lifting
./MASTER_BB_HUNTER_100.sh \
    --target enterprise.com \
    --platform bugcrowd \
    --speed slow \
    --stealth \
    --use-kali \
    --ai
```

### Scenario 3: Quick XSS Hunt
```bash
# Specialized XSS testing only
./bb-auto-hunter.sh \
    --target webapp.com \
    --mode auto \
    --tests xss \
    --speed fast
```

### Scenario 4: IDOR Testing
```bash
./bb-auto-hunter.sh \
    --target api.company.com \
    --mode hybrid
# Choose option 2 (IDOR)
```

---

## 📈 Performance Expectations

| Mode | Time | Subdomains | Vulns Found | CPU | Report |
|------|------|------------|-------------|-----|--------|
| Quick | 15-30 min | 50-200 | 0-5 | Low | Basic |
| Normal | 1-2 hours | 200-1000 | 5-20 | Medium | Good |
| Full + AI | 2-4 hours | 1000+ | 10-50 | High | Excellent |
| Continuous | 24/7 | N/A | Ongoing | Low-Med | Multiple |

---

## 🏆 Tips for Success

1. **Start Small**: Test on known vulnerable apps first (DVWA, etc.)
2. **Use AI**: Always enable AI for better results
3. **Be Patient**: Full scans take time, don't rush
4. **Review Output**: Always manually review before submitting
5. **Stay Legal**: Only test targets you have permission for
6. **Use Stealth**: Production targets should use --stealth
7. **Leverage Kali**: Use --kali for heavy scans to save phone battery
8. **Read Reports**: AI analysis provides valuable insights

---

## 🎬 Getting Started NOW

**Option 1: Quick Test**
```bash
./BB_HUNT_MASTER.sh example.com --quick
```

**Option 2: Full Featured Test**
```bash
./BB_HUNT_MASTER.sh hackerone.com --full --ai --hackerone
```

**Option 3: Launch 24/7 Bot**
```bash
tmux new -s bbhunt
./MASTER_BB_HUNTER_100.sh --continuous --stealth --ai
# Ctrl+B, then D to detach
```

---

**Your automation is ready! Choose your adventure and start hunting! 🎯**
