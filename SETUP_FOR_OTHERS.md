# Setup Guide for New Users

If someone shared this toolkit with you, follow these steps:

## 1. Clone the Repository

```bash
git clone https://github.com/bakerdylan2025/bugbounty-toolkit.git
cd bugbounty-toolkit
```

## 2. Get Your Own API Keys (Required)

### Gemini API Key (Free)
1. Go to: https://makersuite.google.com/app/apikey
2. Sign in with your Google account
3. Click "Create API Key"
4. Copy the key

### Configure Gemini:
```bash
# Add to your ~/.bashrc
echo 'export GEMINI_API_KEY="YOUR-KEY-HERE"' >> ~/.bashrc
source ~/.bashrc
```

### Claude API Key (Optional but Recommended)
1. Go to: https://console.anthropic.com/
2. Create account / sign in
3. Go to API Keys
4. Create a new key

### Configure Claude:
```bash
# If you have claude-cli installed
claude configure
# Enter your API key when prompted
```

## 3. Run Setup

```bash
./setup.sh
```

## 4. Start Hunting!

```bash
./bb-hunt recon example.com
```

---

**Important:** Never share your API keys with anyone! Each person needs their own keys.
