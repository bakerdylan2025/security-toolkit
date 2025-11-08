# Project: AI-Assisted Bug Bounty Operations Center

## 1. Core Objective

This repository serves as the centralized knowledge base and operational framework for a human-AI bug bounty team. The primary goal is to **maximize efficiency through automation and seamless integration** between the Claude Web UI (strategic command), desktop CLI agents (deep analysis), and Termux (field operations).

## 2. System Architecture & Workflow

This framework operates on a "hub-and-spoke" model.

* **Hub (Strategic Command):** The **Claude Web UI**. This is the primary interface for initiating tasks, reviewing findings, and managing the overall strategy. It clones this repository to access all master scripts and documentation.
* **Spoke 1 (Specialized Agents):** **Gemini & Claude CLIs** on the desktop. These are specialist agents for heavy-lifting tasks (e.g., deep code analysis, payload generation, log-file parsing).
* **Spoke 2 (Field Operations):** **Termux** on mobile. This is the forward operating unit for on-the-go, automated reconnaissance and quick-response scripts.

### Visual Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                    CLAUDE WEB UI (Hub)                          │
│                   Strategic Command Center                       │
│                                                                  │
│  • Task Initiation                                              │
│  • Findings Review                                              │
│  • Strategy Management                                          │
│  • Report Polishing                                             │
│  • Clones/Accesses GitHub Repo                                 │
└────────────┬──────────────────────────────┬─────────────────────┘
             │                              │
             │                              │
   ┌─────────▼─────────┐          ┌────────▼──────────┐
   │  SPOKE 1: KALI    │          │  SPOKE 2: TERMUX  │
   │  Desktop CLI      │          │  Field Ops        │
   │  Agents           │          │                   │
   │                   │          │                   │
   │ • Claude CLI      │          │ • Auto Recon      │
   │ • Gemini CLI      │          │ • Quick Response  │
   │ • 300+ Tools      │          │ • Mobile Access   │
   │ • Deep Analysis   │          │ • SSH Server      │
   │ • Heavy Lifting   │          │ • Git Sync        │
   └───────────────────┘          └───────────────────┘
             │                              │
             │                              │
             └──────────────┬───────────────┘
                            │
                    ┌───────▼────────┐
                    │  GITHUB REPO   │
                    │  Data Hub      │
                    │                │
                    │ • Scripts      │
                    │ • Targets      │
                    │ • Findings     │
                    │ • Templates    │
                    └────────────────┘
```

## 3. Master Workflow (Automation-First)

The goal is to be **as hands-off as possible** during the initial phases.

### Phase 1: Initiation (Claude Web → GitHub)
1. **New Program/Target Identified** (e.g., from HackerOne, Bugcrowd, Immunefi)
2. **Claude Web Issues Command**: Creates issue/commit or updates target file
3. **Trigger Mechanism**: Webhook, file watch, or manual SSH command

### Phase 2: Automated Recon (Termux/Desktop)
Claude Web issues a command to trigger `auto_recon.sh`. This script (running on desktop or a Termux session) automatically performs:

* **Subdomain Enumeration**
  - Tools: `subfinder`, `amass`, `assetfinder`
  - Output: `targets/[target]/recon/subdomains.txt`

* **Live Host Discovery**
  - Tools: `httpx`, `httprobe`
  - Output: `targets/[target]/recon/live_hosts.txt`

* **Port Scanning**
  - Tools: `nmap`, `masscan`
  - Output: `targets/[target]/scans/nmap_results.xml`

* **Directory Bruteforcing**
  - Tools: `dirsearch`, `gobuster`, `ffuf`
  - Output: `targets/[target]/scans/directories.txt`

* **Technology Detection**
  - Tools: `wappalyzer`, `whatweb`
  - Output: `targets/[target]/recon/technologies.json`

### Phase 3: Data Consolidation
All output is saved to this repo's `/targets/[target_name]/` directory structure:

```
targets/[target_name]/
├── recon/
│   ├── subdomains.txt
│   ├── live_hosts.txt
│   ├── technologies.json
│   └── endpoints.txt
├── scans/
│   ├── nmap_results.xml
│   ├── nuclei_results.txt
│   └── directories.txt
├── findings/
│   └── [vulnerability reports]
└── evidence/
    ├── screenshots/
    └── logs/
```

### Phase 4: AI Analysis (CLI Agents)
Claude Web instructs Gemini CLI and Claude CLI to parse the recon data.

**Example Task (Gemini CLI):**
```bash
ssh kali@desktop "gemini-cli 'Analyze nmap_results.xml for low-hanging vulnerabilities and prioritize hosts'" < targets/target/scans/nmap_results.xml
```

**Example Task (Claude CLI):**
```bash
ssh kali@desktop "claude-cli 'Review the httpx_results.txt and suggest payloads for potential XSS in the identified URL parameters'" < targets/target/recon/live_hosts.txt
```

**AI Agent Outputs:**
- `targets/[target]/ai_analysis/gemini_vulnerability_prioritization.md`
- `targets/[target]/ai_analysis/claude_xss_suggestions.md`
- `targets/[target]/ai_analysis/exploitation_roadmap.md`

### Phase 5: Manual Exploitation (Human)
You review the AI-generated reports and use the CLI/Termux for manual, hands-on penetration testing:

1. **Review AI Analysis**: Read prioritized targets and suggested attack vectors
2. **Validate Findings**: Test AI-suggested vulnerabilities
3. **Manual Testing**: Perform hands-on exploitation
4. **POC Development**: Create proof-of-concept exploits
5. **Evidence Collection**: Screenshots, request/response logs

### Phase 6: Reporting
All findings are compiled into the `/findings/` directory using the provided templates:

```
findings/[target_name]/
├── vulnerability_001_xss.md          (HackerOne format)
├── vulnerability_002_sqli.md         (Bugcrowd format)
├── vulnerability_003_idor.md         (Immunefi format)
└── evidence/
    ├── poc_scripts/
    ├── screenshots/
    └── http_logs/
```

## 4. Component Integration Details

### 4.1 Claude Web → Desktop CLIs

**Method 1: SSH Command Execution**
```bash
# Claude Web triggers via SSH
ssh kali@desktop "cd ~/bugbounty-toolkit && ./auto_recon.sh target.com"

# CLI agents parse results
ssh kali@desktop "cat targets/target/scans/nmap.xml | claude-cli 'Analyze for vulnerabilities'"
```

**Method 2: GitHub Actions (Automation)**
```yaml
# .github/workflows/ai-analysis.yml
# Triggers when new scan results are pushed
on:
  push:
    paths:
      - 'targets/*/scans/*'
jobs:
  analyze:
    runs-on: ubuntu-latest
    steps:
      - name: Run AI Analysis
        run: |
          claude-cli analyze-scans
          gemini-cli prioritize-targets
```

**Method 3: File-Based Task Queue**
```bash
# Claude Web creates task file
echo "ANALYZE targets/acme/scans/nmap.xml" > tasks/pending/task_001.txt

# Desktop watcher script picks it up
while true; do
  for task in tasks/pending/*.txt; do
    bash process_task.sh "$task"
    mv "$task" tasks/completed/
  done
  sleep 10
done
```

### 4.2 Claude Web → Termux

**Method 1: SSH to Termux**
```bash
# Start SSH server on Termux
pkg install openssh
sshd

# From desktop/Claude Web
ssh -p 8022 termux@PHONE_IP "cd ~/bugbounty-toolkit && ./mobile_recon.sh target.com"
```

**Method 2: Git-Based Communication**
```bash
# Claude Web commits new target
git commit -m "NEW_TARGET: target.com" targets/target.com/README.md

# Termux pulls and auto-processes
cd ~/bugbounty-toolkit
git pull
./process_new_targets.sh  # Detects new targets and runs recon
git add . && git commit -m "Recon results" && git push
```

**Method 3: Termux-API + Webhooks**
```bash
# Termux receives notification
termux-notification --title "New Target" --content "target.com"

# Auto-trigger script
./automation/termux_listener.sh
```

### 4.3 Termux → Desktop CLIs

**Bidirectional SSH:**
```bash
# Termux runs recon, sends to desktop for analysis
ssh kali@desktop "claude-cli 'Analyze these subdomains'" < recon/subdomains.txt

# Desktop sends back analysis
ssh termux@phone "cat > analysis.md" < ai_output.md
```

### 4.4 All Components → GitHub

**Automated Sync:**
```bash
# Each component syncs via git
cd ~/bugbounty-toolkit

# Pull latest tasks/targets
git pull

# Do work (recon, analysis, exploitation)
./do_work.sh

# Push results
git add targets/ findings/
git commit -m "Update: [component] - [task]"
git push
```

## 5. Automation Scripts

### 5.1 auto_recon.sh (Master Reconnaissance)
Location: `automation/workflows/auto_recon.sh`

**Features:**
- Accepts target domain
- Runs all recon tools in parallel
- Consolidates output
- Triggers AI analysis
- Commits results to GitHub

### 5.2 ai_analyze.sh (CLI Agent Coordinator)
Location: `automation/workflows/ai_analyze.sh`

**Features:**
- Distributes tasks to Claude/Gemini CLIs
- Merges analysis results
- Generates exploitation roadmap
- Creates prioritized target list

### 5.3 sync_daemon.sh (Continuous Sync)
Location: `automation/workflows/sync_daemon.sh`

**Features:**
- Watches for new targets (git pull loop)
- Auto-triggers recon on new targets
- Pushes results automatically
- Runs as background daemon

## 6. Communication Protocols

### Task Assignment Format
```json
{
  "task_id": "001",
  "type": "recon|scan|analyze|exploit|report",
  "target": "target.com",
  "priority": "high|medium|low",
  "assigned_to": "kali-claude|kali-gemini|termux",
  "parameters": {
    "tool": "nmap",
    "options": "-sV -sC"
  },
  "output_path": "targets/target/scans/nmap.xml"
}
```

### Result Report Format
```json
{
  "task_id": "001",
  "status": "completed|failed|in_progress",
  "timestamp": "2025-01-08T12:00:00Z",
  "findings_count": 5,
  "output_files": [
    "targets/target/scans/nmap.xml",
    "targets/target/ai_analysis/claude_nmap_analysis.md"
  ],
  "next_actions": [
    "Manual verification of port 8080",
    "Test for XSS on identified forms"
  ]
}
```

## 7. Security & Operational Considerations

### 7.1 API Key Management
- **Never commit API keys to repo**
- Store in `~/.config/bb-toolkit/api-keys.conf` (gitignored)
- Use environment variables loaded at runtime

### 7.2 Target Data Sensitivity
- All target-specific data in gitignored `/targets/` directory
- Only push sanitized findings to public repo
- Use private repo for sensitive operations

### 7.3 SSH Security
- Use SSH keys (no passwords)
- Limit SSH access by IP (if possible)
- Use non-standard ports for Termux SSH
- Keep SSH keys encrypted

### 7.4 Responsible Disclosure
- All testing on authorized targets only
- Follow bug bounty program rules
- No destructive testing
- Immediate reporting of critical findings

## 8. Workflow Optimization Tips

### Maximum Automation
1. **Use Git Hooks**: Auto-trigger scripts on push/pull
2. **Cron Jobs**: Schedule regular pulls/syncs
3. **File Watchers**: Auto-process new data
4. **GitHub Actions**: Cloud-based automation

### Token Optimization
1. **Simple tasks → Gemini** (cheaper, faster)
2. **Complex analysis → Claude** (better reasoning)
3. **Batch processing → Desktop CLIs** (unlimited context)
4. **Final polish → Claude Web** (best UI for review)

### Parallel Processing
```bash
# Run multiple recon tools simultaneously
subfinder -d target.com > subs.txt &
amass enum -d target.com > amass.txt &
assetfinder target.com > assets.txt &
wait

# Merge and deduplicate
cat subs.txt amass.txt assets.txt | sort -u > all_subdomains.txt
```

## 9. Success Metrics

Track these metrics to optimize the workflow:

- **Time from target selection to first finding**: Target < 2 hours
- **Automation percentage**: Target > 80% automated
- **False positive rate**: Target < 10%
- **Valid report generation time**: Target < 30 minutes
- **AI analysis accuracy**: Target > 90%

## 10. Future Enhancements

- [ ] Real-time webhook integration with bug bounty platforms
- [ ] Automated vulnerability validation
- [ ] AI-powered report quality scoring
- [ ] Integration with collaboration tools (Slack, Discord)
- [ ] Automated bounty submission
- [ ] Machine learning for target prioritization
- [ ] Custom payload generation AI
- [ ] Continuous monitoring for new targets

---

**This is a living document. Update as the workflow evolves.**
