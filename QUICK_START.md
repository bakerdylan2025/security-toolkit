# Quick Start Guide

## Initial Setup (One Time)

```bash
cd ~/bugbounty-toolkit

# Install git first
pkg install git curl openssh

# Run setup script
./setup.sh
```

The setup script will:
- ✓ Check for required tools
- ✓ Configure Kali connection
- ✓ Detect available AI platforms
- ✓ Set optimal AI team mode
- ✓ Create configuration file
- ✓ Make scripts executable
- ✓ Initialize git repository

## Initialize Git Repository

```bash
cd ~/bugbounty-toolkit

# Initialize git
git init

# Add files
git add .

# Create initial commit
git commit -m "Initial bug bounty toolkit setup"

# Add your GitHub remote
git remote add origin https://github.com/YOUR_USERNAME/bugbounty-toolkit.git

# Push to GitHub
git push -u origin main
```

## Basic Usage

### 1. Full Automated Hunt (Easiest)

```bash
./bb-hunt hunt target.com
```

This will:
- Run full reconnaissance
- Scan for vulnerabilities
- Analyze with AI team
- Generate POC
- Collect evidence
- Create platform-ready report
- Validate report quality

**Output**: `hunts/target_TIMESTAMP/reports/final-report.md`

### 2. Step-by-Step (More Control)

```bash
# Recon
./bb-hunt recon target.com

# Review AI analysis, then scan
./bb-hunt scan specific-url.com

# Generate report
./bb-hunt report findings.txt -p hackerone

# Validate
./bb-hunt validate reports/draft.md
```

## AI Team Modes

### Choose Your Mode:

**Full Power** (All AIs - Best Quality)
```bash
./bb-hunt hunt target.com --ai-team full
```

**Local Only** (Termux Claude + Gemini)
```bash
./bb-hunt hunt target.com --ai-team local
```

**Lite Mode** (Termux Claude Only - Fastest)
```bash
./bb-hunt hunt target.com --ai-team lite
```

**Remote** (Kali AIs - Tool Heavy)
```bash
./bb-hunt hunt target.com --ai-team remote
```

## Platform-Specific Reports

### HackerOne
```bash
./bb-hunt report findings.txt -p hackerone -s critical -t xss
```

### Bugcrowd
```bash
./bb-hunt report findings.txt -p bugcrowd -s high -t sqli
```

### Immunefi
```bash
./bb-hunt report findings.txt -p immunefi -s critical -t smart-contract
```

## Common Workflows

### Workflow 1: Quick Check
```bash
./bb-hunt recon target.com --quick
# Review results in hunts/target_*/recon/
```

### Workflow 2: Deep Hunt
```bash
./bb-hunt hunt target.com --ai-team full --deep
# Complete analysis, takes longer, uses more tokens
```

### Workflow 3: From Phone to Laptop

**On Phone (Termux):**
```bash
./bb-hunt recon target.com
git add . && git commit -m "Recon from phone"
git push
```

**On Laptop:**
```bash
git pull
./bb-hunt scan hunts/target_*/recon/targets.txt
./bb-hunt report findings.txt
git push
```

## Check Status

```bash
./bb-hunt status
```

Shows:
- Active hunts
- AI availability
- Kali connection
- Recent activity

## Directory Overview

After a hunt, you'll find:

```
hunts/target_TIMESTAMP/
├── recon/              # Subdomains, endpoints, tech stack
├── scans/              # Nuclei, nmap, custom scans
├── findings/           # Validated vulnerabilities
├── evidence/           # Screenshots, logs, POCs
├── ai-outputs/         # AI analysis results
└── reports/            # Final reports
    └── final-report.md ← Submit this!
```

## Troubleshooting

### Can't connect to Kali?
```bash
# Test connection
ssh kali@YOUR_KALI_IP

# If fails, check:
# 1. Is Kali running?
# 2. Is SSH enabled on Kali?
# 3. Can you ping Kali?
# 4. Is SSH key correct?
```

### AI not available?
```bash
# Check what's installed
command -v claude
command -v gemini

# Install if needed
npm install -g @anthropic/claude-cli
```

### Script permission denied?
```bash
chmod +x bb-hunt setup.sh
find automation/scripts -name "*.sh" -exec chmod +x {} \;
```

## Tips

1. **Always run setup first**: `./setup.sh`
2. **Start with full mode**: Best results
3. **Review AI outputs**: AI is smart but not perfect
4. **Test POCs safely**: Only on authorized targets
5. **Keep evidence**: More evidence = better reports
6. **Validate before submit**: Use `./bb-hunt validate`

## Next Steps

1. Run setup: `./setup.sh`
2. Try a test target: `./bb-hunt hunt testsite.com`
3. Review the generated report
4. Customize AI prompts in `ai-integration/prompts/`
5. Add your own tools to `tools/custom-scripts/`

---

**Target in → Valid report out** 🎯
