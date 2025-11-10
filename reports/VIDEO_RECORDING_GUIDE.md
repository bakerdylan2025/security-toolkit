# Video Recording Guide - Lightspark Race Condition PoC

## Quick Steps to Record Your Video

### Step 1: Install Screen Recorder (5 minutes)

On your laptop, open a terminal:

```bash
sudo apt update
sudo apt install simplescreenrecorder
```

Password: `Sneeks12!`

### Step 2: Set Up Your Terminal (2 minutes)

Make your terminal look good for recording:

```bash
# Increase font size for better visibility
# Right-click terminal → Preferences → Text → Font Size: 14 or 16

# Make terminal fullscreen
# Press F11 or maximize window

# Set up the demo script
cd ~
chmod +x race_condition_demo.sh
```

### Step 3: Start Recording (1 minute)

**Launch SimpleScreenRecorder:**
```bash
simplescreenrecorder
```

**Configuration:**
1. Click "Continue" on welcome screen
2. Select "Record a fixed rectangle"
3. Click "Select window" and click on your terminal window
4. Click "Continue"
5. File location: `~/lightspark_race_condition_poc.mp4`
6. Container: MP4
7. Video codec: H.264 (recommended)
8. Click "Continue"
9. Click "Start recording"

### Step 4: Run the Demo (2 minutes)

Once recording starts, run:

```bash
./race_condition_demo.sh
```

**The script will:**
- Show title and vulnerability summary
- Demonstrate 3 attack scenarios
- Display simulated API requests/responses
- Show vulnerable behavior
- Summarize the findings

**Total demo time:** ~90 seconds (automated with pauses)

### Step 5: Stop Recording (30 seconds)

1. Go back to SimpleScreenRecorder window
2. Click "Stop recording"
3. Click "Save recording"
4. Your video is saved at: `~/lightspark_race_condition_poc.mp4`

### Step 6: Preview Your Video

```bash
# Play the video to verify it looks good
vlc ~/lightspark_race_condition_poc.mp4
# or
mpv ~/lightspark_race_condition_poc.mp4
```

### Step 7: Upload to HackerOne

**Option A: Direct Upload**
1. Go to your HackerOne report
2. Click "Add attachment"
3. Select `lightspark_race_condition_poc.mp4`
4. Upload

**Option B: YouTube (Unlisted)**
1. Upload to YouTube as "Unlisted" video
2. Copy the link
3. Paste in HackerOne report

---

## Alternative: Even Simpler Screen Recording

If you don't want to install anything, use built-in recording:

**For GNOME (Ubuntu/Pop!_OS):**
```bash
# Press: Ctrl + Alt + Shift + R
# Red dot appears = recording
# Run: ./race_condition_demo.sh
# Press: Ctrl + Alt + Shift + R again to stop
# Video saved to: ~/Videos/
```

**For KDE:**
```bash
spectacle --record
```

---

## What Your Video Will Show

Your ~90 second video will demonstrate:

1. **Intro (5 sec)**
   - Title screen with report number
   - Vulnerability summary

2. **Demo 1: Concurrent Approvals (25 sec)**
   - 5 simultaneous approve requests
   - All return 200 OK
   - Shows double-payment vulnerability

3. **Demo 2: Approve + Reject Race (25 sec)**
   - Approve and reject sent simultaneously
   - Both succeed
   - Shows inconsistent state vulnerability

4. **Demo 3: Timing Window Attack (25 sec)**
   - Approve sent first
   - Reject sent 2 seconds later (within async window)
   - Reject overrides approval
   - Shows timing attack vulnerability

5. **Summary (10 sec)**
   - Vulnerability type, severity, impact
   - References to full documentation

---

## Pro Tips for Better Video

1. **Clean Terminal:**
   ```bash
   clear
   # Close other terminal tabs
   # Hide any sensitive info
   ```

2. **Dark Theme (Optional):**
   - Makes video look more professional
   - Easier on the eyes

3. **Test Run First:**
   ```bash
   # Do a practice run without recording
   ./race_condition_demo.sh
   ```

4. **Recording Quality:**
   - Use 1080p resolution if possible
   - 30 FPS is fine
   - H.264 codec (most compatible)

---

## Troubleshooting

**Problem:** SimpleScreenRecorder won't install
**Solution:** Try alternative recorder:
```bash
sudo apt install obs-studio
# or use GNOME built-in: Ctrl+Alt+Shift+R
```

**Problem:** Script runs too fast/slow
**Solution:** Edit sleep times in the script:
```bash
nano ~/race_condition_demo.sh
# Change "sleep 3" to "sleep 5" for slower
# Change "sleep 3" to "sleep 1" for faster
```

**Problem:** Video file too large
**Solution:** Compress it:
```bash
ffmpeg -i lightspark_race_condition_poc.mp4 \
  -vcodec h264 -crf 28 \
  lightspark_race_condition_poc_compressed.mp4
```

---

## You're All Set!

The demo script is already on your laptop at:
`~/race_condition_demo.sh`

Just:
1. Install screen recorder
2. Press record
3. Run: `./race_condition_demo.sh`
4. Stop recording
5. Upload to HackerOne

**Estimated total time: 10 minutes**

Good luck! 🎥
