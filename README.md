# Bug Bounty Toolkit

**AI-Powered Bug Bounty Automation**
*Target in → Valid Report out*

Fully automated bug bounty hunting system that integrates Termux, Kali Linux, Claude AI, Gemini AI, and Claude Web for comprehensive vulnerability discovery and professional report generation.

## 🎯 Features

### Full Automation
- **One Command Hunt**: `./bb-hunt hunt target.com` → Complete report
- **AI Team Coordination**: Multiple AI platforms working together
- **Token Optimization**: Smart routing to minimize AI costs
- **Platform-Ready Reports**: HackerOne, Bugcrowd, Immunefi formats

### AI Integration
- **Termux Claude**: Local analysis on mobile
- **Termux Gemini**: Quick validation and batch processing
- **Kali Claude CLI**: Deep analysis with 300+ security tools
- **Kali Gemini CLI**: Alternative perspectives and verification
- **Claude Web**: Complex multi-turn analysis and visual evidence review

### Complete Workflow
1. **Reconnaissance**: Subdomain enum, tech detection, endpoint discovery
2. **Vulnerability Scanning**: Automated scanning with nuclei, nmap, custom tools
3. **AI Analysis**: Multi-platform analysis for exploitability
4. **POC Generation**: Automated proof-of-concept creation
5. **Evidence Collection**: Screenshots, logs, network captures
6. **Report Generation**: Platform-specific professional reports
7. **Validation**: Automated quality checks before submission

## 🚀 Quick Start

### Installation

```bash
# Clone or download toolkit
cd ~/bugbounty-toolkit

# Run setup
chmod +x setup.sh
./setup.sh

# Follow prompts to configure Kali connection and AI platforms
```

### Basic Usage

```bash
# Full automated hunt
./bb-hunt hunt target.com

# Quick recon only
./bb-hunt recon target.com --quick

# Generate report from findings
./bb-hunt report findings.txt -p hackerone -s high

# Validate existing report
./bb-hunt validate my-report.md
```

## 📋 Requirements

### Termux (Mobile/Tablet)
- curl, git, openssh
- claude-cli (optional, recommended)
- gemini-cli (optional, recommended)

### Kali Linux (Desktop/Laptop)
- SSH access from Termux
- Standard Kali tools (300+ available)
- claude-cli (optional, recommended)
- gemini-cli (optional, recommended)

### Optional
- Claude Web account (for advanced analysis)
- Bug bounty platform accounts (HackerOne, Bugcrowd, Immunefi)

## 🏗️ Architecture

```
┌─────────────┐
│   Termux    │ ◄── You provide target
│  (Mobile)   │
└──────┬──────┘
       │
       ├──► Local AI (Claude/Gemini)
       │     - Quick analysis
       │     - Report generation
       │
       ├──► Kali Linux ◄──┐
       │     - Tool execution   │
       │     - Heavy scanning   ├─► Kali AI (Claude/Gemini)
       │     - Deep analysis    │    - Tool result analysis
       │                        │    - Exploitation planning
       └──────────────────────┘
       │
       └──► Claude Web
             - Visual evidence review
             - Complex multi-turn analysis
             - Final report polish
```

## 📁 Directory Structure

```
bugbounty-toolkit/
├── bb-hunt                    # Main orchestrator script
├── setup.sh                   # Setup and configuration
├── config/                    # Configuration files
│   └── bb-config.conf        # Main configuration
├── automation/
│   ├── scripts/              # Core automation scripts
│   │   ├── kali-scan.sh     # Execute Kali tools
│   │   ├── ai-analyze.sh    # AI analysis coordination
│   │   ├── poc-generator.sh # POC creation
│   │   └── validate-report.sh # Report validation
│   └── workflows/            # Complete workflow pipelines
├── ai-integration/
│   ├── claude-cli/          # Claude CLI configs & prompts
│   ├── gemini-cli/          # Gemini CLI configs & prompts
│   ├── claude-web/          # Web integration guides
│   ├── prompts/             # Reusable prompt library
│   │   ├── recon-prompts.md
│   │   ├── exploitation-prompts.md
│   │   └── reporting-prompts.md
│   └── outputs/             # AI analysis outputs
├── reports/
│   └── templates/           # Platform-specific templates
│       ├── hackerone-template.md
│       ├── bugcrowd-template.md
│       └── immunefi-template.md
├── hunts/                   # Active and completed hunts
├── tools/
│   ├── custom-scripts/      # Your custom tools
│   ├── wordlists/          # SecLists, custom wordlists
│   └── payloads/           # Exploitation payloads
├── evidence/               # Evidence collection
├── notes/                  # Methodologies and checklists
└── README.md              # This file
```

## 🎮 Usage Examples

### Full Automated Hunt (Recommended)

```bash
# Complete hunt with all AI platforms
./bb-hunt hunt target.com --ai-team full -p hackerone

# Quick hunt (less thorough, faster)
./bb-hunt hunt target.com --ai-team lite --quick

# Deep hunt (thorough analysis, more tokens)
./bb-hunt hunt target.com --ai-team full --deep
```

### Step-by-Step Manual Control

```bash
# Phase 1: Reconnaissance
./bb-hunt recon target.com

# Phase 2: Scan specific findings
./bb-hunt scan https://api.target.com/endpoint

# Phase 3: Get exploitation suggestions
./bb-hunt exploit findings.txt

# Phase 4: Generate report
./bb-hunt report findings.txt -p bugcrowd -s critical -t sqli

# Phase 5: Validate before submission
./bb-hunt validate reports/final-report.md
```

### Working with AI Platforms

```bash
# Use only Termux Claude (fastest, cheapest)
./bb-hunt hunt target.com --ai-team lite

# Use Termux Claude + Gemini (balanced)
./bb-hunt hunt target.com --ai-team local

# Use Kali AI platforms (tool-heavy analysis)
./bb-hunt hunt target.com --ai-team remote

# Use everything (comprehensive analysis)
./bb-hunt hunt target.com --ai-team full
```

## 🤖 AI Team Modes

### Full Mode (Recommended)
- Uses all available AI platforms
- Comprehensive analysis from multiple perspectives
- Best quality reports
- Higher token usage

### Local Mode
- Termux Claude + Gemini only
- Good for mobile-only hunting
- Balanced performance/cost

### Remote Mode
- Kali Claude + Gemini
- Best for tool-heavy testing
- Requires Kali connection

### Lite Mode
- Termux Claude only
- Fastest, cheapest
- Good for simple vulnerabilities

## 📊 Workflow Details

### 1. Reconnaissance
- Subdomain enumeration (subfinder, amass)
- Live host probing (httpx)
- Technology detection (wappalyzer)
- Endpoint discovery (waybackurls, gau)
- AI prioritization of targets

### 2. Vulnerability Scanning
- Nuclei templates
- Custom vulnerability scans
- Manual testing guidance from AI
- Focused scanning on AI-identified targets

### 3. Exploitation
- AI-generated exploitation strategies
- Automated POC creation
- Payload refinement
- Safe testing practices

### 4. Evidence Collection
- Automated screenshot capture
- HTTP request/response logging
- Network traffic captures
- POC execution logs

### 5. Report Generation
- Platform-specific formatting
- Professional writing
- Complete technical details
- Impact analysis
- Remediation recommendations

### 6. Validation
- Automated quality checks
- Completeness verification
- Platform compliance checking
- Ready-to-submit confirmation

## 🔧 Configuration

Edit `config/bb-config.conf`:

```bash
# Kali connection
KALI_HOST="192.168.1.100"
KALI_USER="kali"
KALI_KEY="~/.ssh/id_rsa"

# AI team mode
AI_TEAM_MODE="full"  # full|local|remote|lite

# Primary platform
PRIMARY_PLATFORM="hackerone"  # hackerone|bugcrowd|immunefi

# Token optimization
TOKEN_OPTIMIZATION=true
PREFER_CHEAP_AI_FOR_SIMPLE_TASKS=true
```

## 📝 Report Templates

Pre-configured templates for:
- **HackerOne**: Standard H1 format with CVSS scoring
- **Bugcrowd**: VRT-aligned reports with P1-P4 severity
- **Immunefi**: Blockchain/smart contract focused reports

All templates include:
- Executive summary
- Technical details
- Reproduction steps
- Impact analysis
- Remediation recommendations
- Evidence references

## 🛡️ Security & Ethics

### Responsible Disclosure
- Only test authorized targets
- Follow bug bounty program rules
- Respect scope limitations
- Don't access unnecessary data

### Safe Testing
- All POCs are non-destructive
- Minimal data access for validation
- Automated cleanup after testing
- Evidence sanitization

### Data Protection
- `.gitignore` prevents committing sensitive data
- Local evidence storage
- Encrypted communication with Kali
- Secure credential management

## 🚦 Status & Monitoring

```bash
# Check system status
./bb-hunt status

# View active hunts
ls -l hunts/

# Check AI availability
./bb-hunt config
```

## 💡 Tips & Best Practices

1. **Start with Full Mode**: Use all AI platforms for best results
2. **Review AI Analysis**: AI is powerful but review findings manually
3. **Validate POCs**: Always test POCs before submission
4. **Keep Evidence**: Comprehensive evidence improves acceptance rates
5. **Use Templates**: Platform-specific templates ensure proper formatting
6. **Token Optimization**: Use lite mode for simple findings

## 🔄 Syncing Between Devices

```bash
# Initialize git repo (first time)
cd ~/bugbounty-toolkit
git init
git remote add origin YOUR_GITHUB_REPO_URL

# Sync from phone (Termux)
git add reports/ notes/ tools/custom-scripts/
git commit -m "Update from phone"
git push

# Sync to laptop
git pull
```

## 🐛 Troubleshooting

### Can't connect to Kali
```bash
# Test SSH connection
ssh -i ~/.ssh/id_rsa kali@kali.local

# Generate SSH key if needed
ssh-keygen -t rsa -b 4096
ssh-copy-id kali@kali.local
```

### AI CLI not found
```bash
# Install Claude CLI
npm install -g @anthropic/claude-cli

# Install Gemini CLI
pip install google-generativeai-cli
```

### Missing tools
```bash
# In Termux
pkg install curl git openssh

# In Kali
sudo apt update && sudo apt install -y subfinder httpx nuclei
```

## 📚 Resources

- [HackerOne Disclosure Guidelines](https://www.hackerone.com/disclosure-guidelines)
- [Bugcrowd VRT](https://bugcrowd.com/vulnerability-rating-taxonomy)
- [OWASP Testing Guide](https://owasp.org/www-project-web-security-testing-guide/)
- [PortSwigger Web Security Academy](https://portswigger.net/web-security)

## 🤝 Contributing

This is your personal toolkit, but feel free to:
- Add custom scripts to `tools/custom-scripts/`
- Create new AI prompts in `ai-integration/prompts/`
- Share anonymized methodology notes
- Improve automation workflows

## 📄 License

Personal use only. Respect bug bounty program terms and responsible disclosure policies.

## 🎯 Support

For toolkit issues:
1. Check `./bb-hunt status`
2. Review configuration in `config/bb-config.conf`
3. Check logs in `hunts/*/logs/`

---

**Happy Hunting! 🎯**

Remember: Target in → Valid report out
