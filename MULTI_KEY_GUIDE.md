# Multi-Key System Guide

Your toolkit supports multiple Gemini API keys for:
- Load balancing (when one hits rate limits)
- Different projects/accounts
- Team collaboration (each member uses their key)

## 🔑 Available Keys

You have **2 Gemini keys** configured:
- **Key 1** (default): Primary key
- **Key 2** (backup): Secondary key

Both are stored securely in `~/.bashrc` (NOT in Git ✓)

---

## 📋 Quick Commands

### Check Which Key is Active
```bash
gemini-status
```

### Switch to Key 1 (default)
```bash
gemini-switch 1
```

### Switch to Key 2 (backup)
```bash
gemini-switch 2
```

---

## 💡 Usage Examples

### Basic Usage (uses default Key 1)
```bash
gemini "Analyze this subdomain list"
```

### Switch When Rate Limited
```bash
# If you hit rate limit on Key 1:
gemini-switch 2
gemini "Continue analysis..."

# Switch back when ready:
gemini-switch 1
```

### Parallel Analysis (Advanced)
```bash
# Use both keys simultaneously
echo "Target 1" | GEMINI_API_KEY="$GEMINI_API_KEY_1" gemini &
echo "Target 2" | GEMINI_API_KEY="$GEMINI_API_KEY_2" gemini &
wait
```

---

## 🚀 Workflow Integration

The `bb-hunt` command automatically uses whichever key is active:

```bash
# Set preferred key
gemini-switch 1

# Run hunt (uses Key 1)
bb-hunt recon target.com

# If rate limited, switch and continue
gemini-switch 2
bb-hunt analyze target.com
```

---

## 🔄 Rate Limits

**Gemini Free Tier:**
- 15 requests per minute
- 1 million tokens per day

**Strategy:**
- Use Key 1 for quick tasks
- Switch to Key 2 when you hit limits
- Both keys reset independently

---

## 🛡️ Security Notes

✅ Keys stored in `~/.bashrc` (local only)
✅ Keys NOT in Git repository
✅ Each key is independent
✅ Safe to share toolkit (others use their own keys)

---

## 🆘 Troubleshooting

### "Rate limit exceeded"
```bash
gemini-switch 2  # Switch to backup key
```

### "API key not found"
```bash
source ~/.bashrc  # Reload environment
gemini-status     # Check active key
```

### Add more keys
```bash
# Edit ~/.bashrc manually
nano ~/.bashrc

# Add:
# export GEMINI_API_KEY_3="your-third-key"
```

---

## 🎯 Best Practices

1. **Default to Key 1** for regular use
2. **Reserve Key 2** for rate limit situations
3. **Check status** if unsure: `gemini-status`
4. **Never commit keys** to Git (already protected)

---

**Your multi-key system is ready!**

Quick test:
```bash
gemini-status           # Check current key
gemini-switch 2         # Switch to Key 2
gemini "Hello from 2!"  # Test it
gemini-switch 1         # Back to Key 1
```
