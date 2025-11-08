# Gemini AI Integration Guide

## Why Add Gemini?

- **Cost Savings**: Use Gemini for quick tasks, save Claude tokens for complex analysis
- **Parallel Processing**: Run both AIs simultaneously for faster results
- **Redundancy**: If one AI is rate-limited, use the other

---

## Quick Setup (10 minutes)

### 1. Get Gemini API Key

Visit: https://makersuite.google.com/app/apikey

1. Sign in with Google account
2. Click "Create API Key"
3. Copy the key

### 2. Install Gemini Python Library

```bash
# Install via pip
pip install google-generativeai

# Verify installation
python3 -c "import google.generativeai as genai; print('Gemini library installed!')"
```

### 3. Configure API Key

```bash
# Add to bashrc (permanent)
echo 'export GEMINI_API_KEY="your-api-key-here"' >> ~/.bashrc
source ~/.bashrc

# Or set for current session
export GEMINI_API_KEY="your-api-key-here"
```

### 4. Test Gemini

```bash
# Use the Gemini wrapper
./tools/gemini-cli.py "Is this a valid XSS payload: <script>alert(1)</script>"
```

---

## Using Gemini with BB-Hunt

The toolkit automatically routes tasks to the most efficient AI:

| Task Type | Routed To | Reason |
|-----------|-----------|--------|
| Quick validation | Gemini | Faster, cheaper |
| Report writing | Claude | Better quality |
| Code analysis | Claude | More accurate |
| Yes/No questions | Gemini | Simple tasks |

### Manual AI Selection

```bash
# Force use of Gemini
bb-hunt analyze findings.txt --ai gemini

# Force use of Claude
bb-hunt analyze findings.txt --ai claude

# Use both (parallel)
bb-hunt analyze findings.txt --ai both
```

---

## Cost Comparison

**Gemini Flash (Free Tier):**
- 15 requests/minute
- 1 million tokens/day
- $0 cost

**Claude (Paid):**
- Higher quality
- Better for complex tasks
- Costs tokens

**Recommended Strategy:**
1. Use Gemini for initial triage (free)
2. Use Claude for deep analysis (paid but better)
3. Use both for validation (redundancy)

---

## Troubleshooting

### "Module not found: google.generativeai"
```bash
pip install --upgrade google-generativeai
```

### "API key not set"
```bash
echo $GEMINI_API_KEY  # Should show your key
# If empty, add to ~/.bashrc again
```

### "Rate limit exceeded"
- Free tier: Wait 1 minute
- Or switch to Claude temporarily

---

## Advanced: Custom Prompts

Edit `ai-integration/prompts/` to customize how AIs analyze findings:

```bash
# Example: Custom recon prompt for Gemini
nano ai-integration/prompts/recon-prompts.md
```

The toolkit automatically uses these prompts when calling AIs.

---

## Next Steps

- ✅ Gemini installed
- ⏭️ Test with: `bb-hunt recon example.com`
- ⏭️ Set up Kali integration (Phase 3)
