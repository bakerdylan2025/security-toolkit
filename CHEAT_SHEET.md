# Bug Bounty Toolkit - Cheat Sheet

## 🚀 Quick Start (First Time)

```bash
cd ~/bugbounty-toolkit
pkg install git curl openssh        # Install basics
./setup.sh                           # Configure everything
./test-integration.sh                # Test all integrations
./bb-hunt hunt test.com              # Try first hunt!
```

## 📱 AI Integration Setup

### Termux (Phone)
```bash
# Claude CLI
npm install -g @anthropic/claude-cli
claude configure                     # Enter API key

# Gemini CLI
pip install google-generativeai
export GEMINI_API_KEY="your-key"
echo 'export GEMINI_API_KEY="key"' >> ~/.bashrc

# Test
echo "test" | claude "repeat this"
```

### Kali (Laptop)
```bash
# On Kali machine:
sudo apt install nodejs npm python3-pip
npm install -g @anthropic/claude-cli
pip install google-generativeai
claude-cli configure                 # Enter API key
export GEMINI_API_KEY="your-key"

# Enable SSH
sudo systemctl start ssh
sudo systemctl enable ssh

# From Termux, copy SSH key:
ssh-copy-id kali@YOUR_KALI_IP
```

## 🎯 Main Commands

```bash
# Full automated hunt
./bb-hunt hunt target.com

# Specific phases
./bb-hunt recon target.com           # Reconnaissance only
./bb-hunt scan target.com            # Vulnerability scanning
./bb-hunt exploit findings.txt       # Exploitation help
./bb-hunt report findings.txt        # Generate report
./bb-hunt validate report.md         # Check quality

# System
./bb-hunt status                     # Check system status
./bb-hunt config                     # Edit configuration
./bb-hunt help                       # Full help
```

## 🤖 AI Team Modes

```bash
# All AIs (recommended)
./bb-hunt hunt target.com --ai-team full

# Phone only (Claude + Gemini)
./bb-hunt hunt target.com --ai-team local

# Kali only (with tools)
./bb-hunt hunt target.com --ai-team remote

# Claude only (fastest)
./bb-hunt hunt target.com --ai-team lite
```

## 📊 Platform-Specific Reports

```bash
# HackerOne
./bb-hunt report findings.txt -p hackerone -s critical -t xss

# Bugcrowd
./bb-hunt report findings.txt -p bugcrowd -s high -t sqli

# Immunefi
./bb-hunt report findings.txt -p immunefi -s critical -t reentrancy
```

## 🔧 Direct AI Usage

### Local (Termux)
```bash
# Quick analysis with Claude
cat scan-results.txt | claude "Identify vulnerabilities"

# Quick validation with Gemini
echo "Is <script>alert(1)</script> valid XSS?" | gemini

# Generate payloads
claude "Generate XSS payloads for attribute context"
```

### Remote (Kali)
```bash
# Run tool and analyze
ssh kali@kali.local "nmap target.com" | claude "Analyze ports"

# Execute on Kali, analyze on Kali
ssh kali@kali.local "nuclei -u target.com | claude-cli 'Summarize'"

# Use Kali's AI directly
ssh kali@kali.local 'echo "SQL injection test" | claude-cli "Generate payloads"'
```

## 🛠️ Manual Workflows

### Kali Tool Execution
```bash
# Run specific tool via script
./automation/scripts/kali-scan.sh nmap target.com "-sV -sC"
./automation/scripts/kali-scan.sh nuclei target.com "-t cves/"
./automation/scripts/kali-scan.sh subfinder target.com

# Results saved to: scans/{tool}/
```

### AI Analysis
```bash
# Analyze scan results
./automation/scripts/ai-analyze.sh scans/nmap/results.txt vuln claude
./automation/scripts/ai-analyze.sh scans/nuclei/results.txt exploit gemini

# Compare both AIs
./automation/scripts/ai-analyze.sh results.txt vuln both
# Creates comparison report
```

### POC Generation
```bash
# Auto-generate POC from AI analysis
./automation/scripts/poc-generator.sh ai-outputs/exploitation-plan.md

# Creates executable POC script
# Review and run: bash poc.sh
```

### Report Validation
```bash
# Check report quality
./automation/scripts/validate-report.sh reports/draft.md

# Output:
# ✓ VALID - Ready for submission (9+/10)
# ⚠ NEEDS REVIEW - Mostly complete (7-8/10)
# ✗ INVALID - Not ready (<7/10)
```

## 📁 Important Paths

```bash
# Active hunts
cd ~/bugbounty-toolkit/hunts/target_TIMESTAMP/

# Reports ready for submission
cd ~/bugbounty-toolkit/hunts/*/reports/final-report.md

# AI analysis outputs
cd ~/bugbounty-toolkit/ai-integration/outputs/

# Evidence
cd ~/bugbounty-toolkit/evidence/

# Templates
cd ~/bugbounty-toolkit/reports/templates/

# Custom scripts
cd ~/bugbounty-toolkit/tools/custom-scripts/
```

## 🔄 Git Workflow

```bash
# First time setup
cd ~/bugbounty-toolkit
git init
git remote add origin https://github.com/YOU/bugbounty-toolkit.git

# Daily workflow
git add reports/ notes/ tools/custom-scripts/
git commit -m "Update from phone/laptop"
git push

# Sync to other device
git pull
```

## 🧪 Testing & Debugging

```bash
# Test all integrations
./test-integration.sh

# Test SSH to Kali
ssh kali@YOUR_KALI_IP "hostname"

# Test local AI
echo "test" | claude "respond with OK"
echo "test" | gemini "respond with OK"

# Test remote AI
ssh kali@kali.local "echo test | claude-cli 'respond OK'"

# Check logs
tail -f hunts/*/logs/*.log

# Verbose mode (add to any command)
bash -x ./bb-hunt hunt target.com
```

## 🎨 Claude Web Workflow

```bash
# 1. Generate package
./bb-hunt hunt target.com --ai-team full --web-prep

# 2. Package location
cd hunts/target_*/claude-web-package/

# 3. Upload to claude.ai
# - Create new Project
# - Upload entire folder
# - Paste prompt from PROMPT.txt

# 4. Get polished report from Claude Web

# 5. Save final version
# Copy to: reports/claude-web-final.md
```

## ⚡ Speed vs Quality

```bash
# Quick scan (fast, less thorough)
./bb-hunt hunt target.com --quick --ai-team lite

# Balanced (recommended)
./bb-hunt hunt target.com --ai-team full

# Deep scan (slow, very thorough)
./bb-hunt hunt target.com --deep --ai-team full
```

## 🔐 Security Best Practices

```bash
# Secure API keys
mkdir -p ~/.config/bb-toolkit
chmod 700 ~/.config/bb-toolkit
echo 'export ANTHROPIC_API_KEY="sk-..."' > ~/.config/bb-toolkit/keys
chmod 600 ~/.config/bb-toolkit/keys
echo 'source ~/.config/bb-toolkit/keys' >> ~/.bashrc

# Never commit secrets
cat .gitignore  # Check what's excluded

# Only test authorized targets
./bb-hunt hunt target.com  # Only if you have permission!

# Review POCs before running
cat findings/poc.sh        # Always review generated scripts
```

## 💡 Pro Tips

```bash
# 1. Use full mode for best results
./bb-hunt hunt target.com --ai-team full

# 2. Review AI suggestions manually
cat ai-outputs/*           # Don't blindly trust AI

# 3. Keep evidence organized
ls evidence/screenshots/   # Name files descriptively

# 4. Validate before submitting
./bb-hunt validate report.md

# 5. Use templates
cp reports/templates/hackerone-template.md reports/my-report.md

# 6. Chain commands
./bb-hunt recon target.com && \
./bb-hunt scan results.txt && \
./bb-hunt report findings.txt

# 7. Background long scans
./bb-hunt hunt target.com --deep &
# Check progress: tail -f hunts/*/logs/hunt.log

# 8. Compare AI outputs
diff ai-outputs/claude.md ai-outputs/gemini.md
```

## 📚 Common Scenarios

### Scenario 1: Mobile Recon → Desktop Exploitation
```bash
# On phone (Termux)
./bb-hunt recon target.com --ai-team local
git commit -am "Recon complete" && git push

# On laptop (Kali)
git pull
./bb-hunt scan hunts/target_*/ai-outputs/priority.txt --ai-team remote
./bb-hunt report findings.txt -p hackerone
git push
```

### Scenario 2: Quick Finding → Fast Report
```bash
# Found something manually? Get AI help:
echo "XSS in /profile param=name payload=<script>alert(1)</script>" > finding.txt
./bb-hunt exploit finding.txt --ai-team local
./bb-hunt report ai-outputs/exploitation.md -p hackerone
```

### Scenario 3: Multiple Targets
```bash
# Create target list
cat > targets.txt << EOF
target1.com
target2.com
target3.com
EOF

# Hunt each (run in parallel or loop)
for target in $(cat targets.txt); do
    ./bb-hunt hunt $target --ai-team full &
done
wait
echo "All hunts complete!"
```

## 🆘 Quick Fixes

```bash
# Can't connect to Kali?
ping YOUR_KALI_IP                    # Network OK?
ssh kali@YOUR_KALI_IP                # Manual test
./setup.sh                           # Reconfigure

# AI not working?
echo $ANTHROPIC_API_KEY              # Key set?
echo $GEMINI_API_KEY                 # Key set?
source ~/.bashrc                     # Reload env
claude configure                     # Reconfigure

# Scripts not running?
chmod +x bb-hunt setup.sh
find automation/scripts -name "*.sh" -exec chmod +x {} \;

# Missing directories?
./setup.sh                           # Recreate structure
```

## 📞 Support

```bash
# Check toolkit status
./bb-hunt status

# Run integration tests
./test-integration.sh

# View configuration
cat config/bb-config.conf

# Check specific file
ls -la ~/bugbounty-toolkit/
```

---

## 🎯 Most Common Usage

**90% of the time, you'll use:**
```bash
./bb-hunt hunt target.com
```

**That's it!** Everything else is automatic. 🚀

---

**Print this or keep handy for quick reference!**
