# Kali Linux Integration - Full Power Mode

## Overview

Connect your Termux (phone) to Kali Linux (laptop) for maximum scanning power.

**Benefits:**
- Access to 300+ security tools (nuclei, sqlmap, metasploit, etc.)
- More CPU/RAM for intensive scans
- Run scans remotely while phone is mobile
- 4-AI team (Termux Claude/Gemini + Kali Claude/Gemini)

---

## Prerequisites

- Kali Linux laptop/VM on same network OR accessible via public IP/VPN
- SSH access to Kali
- 30 minutes setup time

---

## Part 1: Kali Linux Setup (on your laptop)

### 1. Enable SSH Server

```bash
# On Kali
sudo systemctl start ssh
sudo systemctl enable ssh

# Verify SSH is running
sudo systemctl status ssh
```

### 2. Find Kali IP Address

```bash
# On Kali
ip addr show

# Look for:
# - WiFi: wlan0 or wlp*
# - Ethernet: eth0 or enp*
# Note the IP address (e.g., 192.168.1.100)
```

### 3. Configure Firewall (if enabled)

```bash
# On Kali
sudo ufw allow 22/tcp
sudo ufw reload
```

### 4. Install AI CLIs on Kali

#### Claude CLI:
```bash
# On Kali
sudo apt update
sudo apt install -y nodejs npm

# Install Claude CLI
sudo npm install -g @anthropic/claude-cli

# Configure with API key
claude configure
# Enter your Anthropic API key when prompted
```

#### Gemini CLI:
```bash
# On Kali
pip3 install google-generativeai

# Add to bashrc
echo 'export GEMINI_API_KEY="your-key-here"' >> ~/.bashrc
source ~/.bashrc
```

### 5. Install Essential Tools (if missing)

```bash
# On Kali
sudo apt install -y \
  nmap \
  nuclei \
  subfinder \
  httpx \
  sqlmap \
  nikto \
  dirsearch \
  ffuf \
  gobuster \
  amass

# Update nuclei templates
nuclei -update-templates
```

---

## Part 2: Termux Setup (on your phone)

### 1. Generate SSH Key (if you don't have one)

```bash
# On Termux
ssh-keygen -t rsa -b 4096
# Press Enter for all prompts (use defaults)
```

### 2. Copy SSH Key to Kali

```bash
# On Termux (replace with your Kali IP)
ssh-copy-id kali@192.168.1.100

# Enter Kali password when prompted
```

### 3. Test Connection

```bash
# On Termux
ssh kali@192.168.1.100 "echo 'Connection successful!'"

# Should print: Connection successful!
# No password should be required
```

### 4. Update BB-Hunt Config

```bash
# On Termux
nano config/bb-config.conf

# Edit these lines:
KALI_HOST="192.168.1.100"  # Your Kali IP
KALI_USER="kali"           # Your Kali username
KALI_PORT="22"
```

### 5. Test Integration

```bash
# On Termux
./tools/kali-helper.sh test

# Should show:
# ✓ SSH connection OK
# ✓ Tools available
# ✓ AI CLIs configured
```

---

## Part 3: Using Kali Integration

### Remote Scanning

```bash
# Run scan on Kali from Termux
bb-hunt scan target.com --remote

# Workflow:
# 1. Termux sends target to Kali
# 2. Kali runs nuclei, nmap, sqlmap
# 3. Results sent back to Termux
# 4. Termux AI analyzes results
```

### AI Team Modes with Kali

```bash
# Use remote AI team (Kali Claude + Gemini)
bb-hunt hunt target.com --ai-team remote

# Use full team (all 4 AIs)
bb-hunt hunt target.com --ai-team full
```

### Manual Remote Execution

```bash
# Run any command on Kali
ssh kali@192.168.1.100 "nmap -sV target.com"

# Or use helper script
./tools/kali-helper.sh exec "nuclei -u https://target.com"
```

---

## Part 4: Advanced Setup

### A) Public Internet Access (Optional)

If Kali is not on same network:

**Option 1: Tailscale VPN (Recommended)**
```bash
# On both Kali and Termux
curl -fsSL https://tailscale.com/install.sh | sh
sudo tailscale up

# Use Tailscale IP in config (100.x.x.x)
```

**Option 2: Port Forwarding**
```bash
# On Kali router
# Forward port 2222 to Kali:22

# On Termux config
KALI_HOST="your-public-ip"
KALI_PORT="2222"
```

### B) Automated Result Sync

```bash
# On Termux - auto-sync scan results
./tools/kali-helper.sh sync

# Downloads all scan results from Kali to Termux
```

### C) Persistent SSH Connection

```bash
# On Termux - keep connection alive
./tools/kali-helper.sh keepalive
```

---

## Troubleshooting

### "Connection refused"
```bash
# On Kali - check SSH is running
sudo systemctl status ssh

# On Kali - check firewall
sudo ufw status

# On Termux - check IP is correct
ping 192.168.1.100
```

### "Permission denied (publickey)"
```bash
# On Termux - re-copy SSH key
ssh-copy-id kali@192.168.1.100
```

### "Command not found: nuclei"
```bash
# On Kali - install tools
sudo apt install nuclei
# or install via Go
go install -v github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest
```

### "Kali not reachable"
```bash
# Check network connectivity
# On Termux
nmap -Pn 192.168.1.100

# Try traceroute
traceroute 192.168.1.100
```

---

## Security Best Practices

1. **Use SSH keys, not passwords**
2. **Keep Kali SSH on non-standard port** (e.g., 2222)
3. **Use firewall** - only allow Termux IP
4. **Use VPN** for remote access (Tailscale recommended)
5. **Never expose SSH to public internet** without protection

---

## What You Get

After setup, you can:

✅ Run nuclei scans from your phone (executed on Kali)
✅ Use all Kali tools remotely
✅ 4-AI parallel analysis
✅ Phone stays light, laptop does heavy lifting
✅ Results auto-sync back to phone

---

## Quick Reference

```bash
# Test connection
./tools/kali-helper.sh test

# Run remote scan
bb-hunt scan target.com --remote

# Use full AI team
bb-hunt hunt target.com --ai-team full

# Execute command on Kali
./tools/kali-helper.sh exec "your-command"

# Sync results
./tools/kali-helper.sh sync
```

---

## Next: Run Your First Hunt!

```bash
# Full power mode test
bb-hunt hunt example.com --ai-team full --deep

# This will:
# 1. Use Python recon on Termux
# 2. Send targets to Kali for nuclei scan
# 3. Analyze with all 4 AIs in parallel
# 4. Generate platform-ready report
# 5. Sync everything back to Termux
```

Happy hunting with maximum power! 🚀
