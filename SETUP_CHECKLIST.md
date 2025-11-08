# Setup Checklist - Making Your Toolkit Fully Functional

## Current Status
- ✅ Toolkit structure created
- ✅ bb-hunt main script ready
- ✅ Git version control configured
- ✅ Claude CLI installed
- ✅ Cross-platform recon script ready
- ⚠️  Tools not installed
- ⚠️  Workflow scripts missing
- ⚠️  AI team not fully connected

---

## 🎯 Phase 1: CORE FUNCTIONALITY (Start Here!)

### 1. Install Essential Recon Tools (30 mins)
These are the minimum tools needed for basic reconnaissance:

```bash
# Install Go (needed for most tools)
pkg install golang

# Set up Go environment
export GOPATH=$HOME/go
export PATH=$PATH:$GOPATH/bin
echo 'export GOPATH=$HOME/go' >> ~/.bashrc
echo 'export PATH=$PATH:$GOPATH/bin' >> ~/.bashrc

# Install core recon tools
go install -v github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install -v github.com/projectdiscovery/httpx/cmd/httpx@latest
go install -v github.com/tomnomnom/assetfinder@latest

# Install nmap
pkg install nmap

# Verify installation
subfinder -version
httpx -version
assetfinder -h
nmap --version
```

**After this step, you can run:** `bb-hunt recon target.com`

---

### 2. Create Missing Workflow Scripts (15 mins)

The bb-hunt script references workflow files that don't exist yet. We need to create:

- ✅ `automation/scripts/auto_recon.sh` (already done!)
- ⚠️  `automation/workflows/recon-pipeline.sh`
- ⚠️  `automation/workflows/scan-pipeline.sh`
- ⚠️  `automation/workflows/exploit-workflow.sh`
- ⚠️  `automation/workflows/report-workflow.sh`
- ⚠️  `automation/workflows/validate-workflow.sh`

**Do you want me to create these now?**

---

### 3. Run Setup Script (5 mins)

```bash
./setup.sh
```

This will:
- Check for installed tools
- Configure paths
- Set up directories
- Test AI connections

---

## 🚀 Phase 2: ENHANCED FUNCTIONALITY

### 4. Install Scanning Tools (Optional - 20 mins)

For vulnerability scanning capabilities:

```bash
# Web scanner
go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest

# Directory brute-forcing
go install -v github.com/ffuf/ffuf@latest

# Technology detection
pkg install python
pip install whatweb

# Update nuclei templates
nuclei -update-templates
```

**After this step, you can run:** `bb-hunt scan target.com`

---

### 5. Add Gemini AI (Optional - 10 mins)

For dual-AI analysis (saves Claude tokens):

```bash
# Install Python if not already
pkg install python

# Install Gemini
pip install google-generativeai

# Get API key from: https://makersuite.google.com/app/apikey
export GEMINI_API_KEY="your-key-here"
echo 'export GEMINI_API_KEY="your-key"' >> ~/.bashrc

# Test it
python3 -c "import google.generativeai as genai; print('Gemini ready!')"
```

**After this step:** AI team can work in parallel, reducing costs

---

## 🔥 Phase 3: FULL POWER MODE

### 6. Connect Kali Laptop (Optional - 30 mins)

For heavy-duty scanning with 300+ tools:

**On Kali:**
```bash
sudo systemctl start ssh
sudo systemctl enable ssh
ip addr show  # Note your IP
```

**On Termux:**
```bash
# Test connection (replace IP)
ssh kali@192.168.1.XXX

# Copy SSH key
ssh-copy-id kali@192.168.1.XXX

# Update config
nano config/bb-config.conf
# Set: KALI_HOST="192.168.1.XXX"
# Set: KALI_USER="kali"
```

**After this step:** Can use `--ai-team remote` for maximum power

---

### 7. Install Kali AI CLIs (Optional - 20 mins)

**On Kali via SSH:**
```bash
# Install Claude
sudo apt install nodejs npm
sudo npm install -g @anthropic/claude-cli
claude configure

# Install Gemini
pip3 install google-generativeai
export GEMINI_API_KEY="your-key"
```

**After this step:** Full 4-AI team operational

---

## 📊 Functionality Matrix

| Phase | What Works | Time | Difficulty |
|-------|------------|------|------------|
| **After Phase 1** | Basic recon, subdomain enum, live host detection | 50 min | Easy |
| **After Phase 2** | Full recon + vulnerability scanning + AI analysis | +30 min | Medium |
| **After Phase 3** | Everything + Kali integration + 4-AI team | +50 min | Advanced |

---

## 🎬 Recommended Next Steps

### For Immediate Testing (Choose One):

**A) Minimal Setup (15 mins):**
```bash
# Just install Go tools
pkg install golang
go install github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest
go install github.com/projectdiscovery/httpx/cmd/httpx@latest

# Test it
bb-hunt recon example.com
```

**B) Full Termux Setup (1 hour):**
```bash
# Do Phase 1 + Phase 2
# Creates fully functional toolkit on phone
```

**C) Complete Setup (2 hours):**
```bash
# Do all phases
# Maximum power with Kali integration
```

---

## 🆘 Quick Help

### I just want to test it NOW:
```bash
# The recon script works with basic tools
pkg install nmap
bb-hunt recon example.com
# Will use nmap only, skip missing tools
```

### I want full power:
```bash
# Follow Phase 1 → Phase 2 → Phase 3
# Start with Phase 1 (50 minutes)
```

### I want to contribute to development:
```bash
# Help create missing workflow scripts
# Check: automation/workflows/ (currently empty)
```

---

## ⚡ What Should YOU Do Next?

**Tell me what you want:**

1. **"Install Phase 1 tools"** - I'll guide you through essential tool installation
2. **"Create workflow scripts"** - I'll build the missing automation scripts
3. **"Test with minimal setup"** - Let's test recon with just nmap
4. **"Full setup guide"** - I'll walk you through everything step-by-step

**What's your priority?**
