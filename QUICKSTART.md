# Quick Start Guide

Get your rooted Android environment running in 3 simple steps!

## Prerequisites

Before you start, download these files:

### 1. Magisk APK (Required for root access)
- **Download**: https://github.com/topjohnwu/Magisk/releases
- **Version**: 26.0 or later
- **Save as**: `magisk/Magisk.apk`

### 2. OpenGApps Package (Required for Play Store)
- **Download**: https://opengapps.org/
- **Configuration**:
  - Platform: **x86_64**
  - Android: **13.0**
  - Variant: **pico** (smallest, recommended)
- **Save as**: `gapps/open_gapps.zip`

### 3. Custom APKs (Optional)
- Place any APK files in `apks/` directory
- They will be installed automatically

## Step 1: Open in Codespaces

Click this button to create a new Codespace:

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new)

Or manually:
1. Go to your repository on GitHub
2. Click the green "Code" button
3. Select "Codespaces" tab
4. Click "Create codespace on main"

## Step 2: Wait for Setup

The setup runs automatically and takes **5-10 minutes**:

```
✓ Checking Docker engine...
✓ Installing ADB tools...
✓ Pulling Docker images...
✓ Starting Docker Compose services...
✓ Waiting for Android to boot...
✓ Installing Magisk...
✓ Installing OpenGApps...
✓ Installing custom APKs...
✓ Checking Web UI accessibility...

=========================================
System is READY!
=========================================
Access Web UI at: http://localhost:8080
ADB available at: localhost:5555
```

## Step 3: Access Your Android Device

### Option A: Web UI (Recommended)

1. Look for the port forwarding notification
2. Click "Open in Browser" for port 8080
3. Or go to the "Ports" tab and click the globe icon next to 8080

You'll see the Android screen in your browser!

### Option B: ADB Command Line

```bash
# Connect to the device
adb connect localhost:5555

# Verify connection
adb devices

# Open a shell
adb shell

# Test root access
adb shell su -c 'whoami'
# Should output: root
```

## What's Next?

### Install Apps from Play Store

1. Open the web UI
2. Find the Play Store icon
3. Sign in with your Google account
4. Download and install apps

### Install APKs via ADB

```bash
adb install -r /path/to/your-app.apk
```

### Run Shell Commands

```bash
# List installed packages
adb shell pm list packages

# Take a screenshot
adb shell screencap /sdcard/screenshot.png
adb pull /sdcard/screenshot.png

# Record screen
adb shell screenrecord /sdcard/demo.mp4
```

### Test Root Access

```bash
# Check root
adb shell su -c 'id'

# Mount system as read-write
adb shell su -c 'mount -o rw,remount /system'

# Install system app
adb shell su -c 'cp /sdcard/app.apk /system/app/'
```

## Troubleshooting

### Setup Failed?

Check the logs:
```bash
docker logs redroid
docker logs scrcpy-web
```

### Can't Access Web UI?

1. Check the Ports tab in Codespaces
2. Ensure port 8080 is forwarded
3. Try restarting: `docker-compose restart scrcpy-web`

### Android Won't Boot?

```bash
# Check container status
docker ps -a

# Restart Android
docker-compose restart redroid

# Wait for boot
bash scripts/wait-for-android.sh 5555 300
```

### Need to Start Over?

```bash
# Stop everything
docker-compose down

# Remove all data (WARNING: Deletes everything!)
docker volume rm android-data

# Start fresh
docker-compose up -d
```

## Performance Tips

- Use a **4-core Codespace** for better performance
- Close unused Android apps to save resources
- Use **pico** OpenGApps variant (smallest)
- Limit screen resolution if laggy

## Getting Help

- 📖 Full documentation: [README.md](README.md)
- 🔧 Troubleshooting guide: [docs/TROUBLESHOOTING.md](docs/TROUBLESHOOTING.md)
- 🏗️ Architecture details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

## Common Commands Reference

```bash
# Restart everything
docker-compose restart

# View Android logs
docker logs redroid

# View Web UI logs
docker logs scrcpy-web

# Connect ADB
adb connect localhost:5555

# Install APK
adb install -r app.apk

# Push file to device
adb push local-file.txt /sdcard/

# Pull file from device
adb pull /sdcard/file.txt

# Open shell
adb shell

# Run command as root
adb shell su -c 'command'

# Reboot device
adb reboot

# Check boot status
adb shell getprop sys.boot_completed
```

---

**Enjoy your rooted Android environment!** 🎉
