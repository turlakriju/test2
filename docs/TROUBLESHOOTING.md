# Troubleshooting Guide

This guide covers common issues and their solutions for the Rooted Android Codespace environment.

## Table of Contents

- [Docker Engine Errors](#docker-engine-errors)
- [Android Boot Timeout](#android-boot-timeout)
- [APK Installation Errors](#apk-installation-errors)
- [Magisk Installation Errors](#magisk-installation-errors)
- [OpenGApps Installation Errors](#opengapps-installation-errors)
- [Web UI Accessibility Errors](#web-ui-accessibility-errors)
- [Persistence Volume Errors](#persistence-volume-errors)
- [Performance Issues](#performance-issues)

---

## Docker Engine Errors

### Error: "Docker engine not available"

**Symptoms:**
- Setup fails immediately with "Docker engine not available"
- `docker info` command fails

**Causes:**
- Docker-in-Docker feature not loaded
- Docker daemon not started
- Insufficient permissions

**Solutions:**

1. **Verify DevContainer configuration:**
   ```bash
   cat .devcontainer/devcontainer.json
   ```
   Ensure it includes:
   ```json
   "features": {
     "ghcr.io/devcontainers/features/docker-in-docker:2": {}
   }
   ```

2. **Restart the Codespace:**
   - Stop the Codespace
   - Start it again
   - Wait for full initialization

3. **Check Docker status:**
   ```bash
   systemctl status docker
   ```

4. **Manual Docker start:**
   ```bash
   sudo systemctl start docker
   ```

---

## Android Boot Timeout

### Error: "Android boot timeout"

**Symptoms:**
- Setup hangs at "Waiting for Android to boot"
- Timeout after 300 seconds
- `sys.boot_completed` never reaches 1

**Causes:**
- Insufficient resources (CPU/RAM)
- Corrupted Android data volume
- redroid container crash

**Solutions:**

1. **Check container status:**
   ```bash
   docker ps -a
   docker logs redroid
   ```

2. **Restart redroid container:**
   ```bash
   docker-compose restart redroid
   bash scripts/wait-for-android.sh 5555 300
   ```

3. **Check resource allocation:**
   ```bash
   docker stats redroid
   ```
   Ensure at least 2GB RAM is available.

4. **Clear Android data (nuclear option):**
   ```bash
   docker-compose down
   docker volume rm android-data
   docker-compose up -d
   ```
   **Warning:** This deletes all Android data!

5. **Increase timeout:**
   Edit `scripts/wait-for-android.sh` and increase timeout:
   ```bash
   bash scripts/wait-for-android.sh 5555 600  # 10 minutes
   ```

6. **Check for errors in logs:**
   ```bash
   docker logs redroid 2>&1 | grep -i error
   ```

---

## APK Installation Errors

### Error: "Failed to install [APK_NAME] after 3 attempts"

**Symptoms:**
- APK installation fails repeatedly
- Error messages in logs

**Causes:**
- Corrupted APK file
- Incompatible architecture
- Insufficient storage
- Invalid APK signature

**Solutions:**

1. **Verify APK integrity:**
   ```bash
   apksigner verify apks/YourApp.apk
   ```

2. **Check APK info:**
   ```bash
   aapt dump badging apks/YourApp.apk
   ```

3. **Manual installation:**
   ```bash
   adb connect localhost:5555
   adb install -r apks/YourApp.apk
   ```

4. **Check storage space:**
   ```bash
   adb shell df /data
   ```

5. **Check ADB connection:**
   ```bash
   adb devices
   ```
   Should show: `localhost:5555 device`

6. **Re-download APK:**
   - Delete corrupted APK
   - Download fresh copy
   - Verify checksum if available

---

## Magisk Installation Errors

### Error: "Magisk APK not found"

**Symptoms:**
- Setup reports Magisk APK missing
- Path shown: `/workspace/magisk/Magisk.apk`

**Solutions:**

1. **Download Magisk:**
   ```bash
   cd magisk
   wget https://github.com/topjohnwu/Magisk/releases/download/v26.1/Magisk-v26.1.apk
   mv Magisk-v26.1.apk Magisk.apk
   ```

2. **Verify file exists:**
   ```bash
   ls -lh magisk/Magisk.apk
   ```

3. **Re-run installation:**
   ```bash
   bash scripts/install-magisk.sh
   ```

### Error: "Root verification failed"

**Symptoms:**
- Magisk installs but root check fails
- `su -c 'whoami'` doesn't return "root"

**Solutions:**

1. **Check privileged mode:**
   ```bash
   docker inspect redroid | grep Privileged
   ```
   Should show: `"Privileged": true`

2. **Verify Magisk app installed:**
   ```bash
   adb shell pm list packages | grep magisk
   ```

3. **Manual root test:**
   ```bash
   adb shell
   su
   whoami
   ```

4. **Reinstall Magisk:**
   ```bash
   adb uninstall com.topjohnwu.magisk
   bash scripts/install-magisk.sh
   ```

---

## OpenGApps Installation Errors

### Error: "OpenGApps package not found"

**Symptoms:**
- Setup reports OpenGApps missing
- Path shown: `/workspace/gapps/open_gapps.zip`

**Solutions:**

1. **Download OpenGApps:**
   - Go to: https://opengapps.org/
   - Select: Platform=x86_64, Android=13.0, Variant=pico
   - Download and place in `gapps/` directory
   - Rename to `open_gapps.zip`

2. **Verify file:**
   ```bash
   ls -lh gapps/open_gapps.zip
   unzip -l gapps/open_gapps.zip | head
   ```

### Error: "Failed to boot after OpenGApps installation"

**Symptoms:**
- Device reboots but never completes boot
- Stuck at boot animation

**Causes:**
- Wrong OpenGApps variant (too large)
- Version mismatch
- Insufficient storage

**Solutions:**

1. **Use smaller variant:**
   - Download "pico" or "nano" instead of "stock"
   - Pico is the smallest and most stable

2. **Check Android version:**
   ```bash
   adb shell getprop ro.build.version.release
   ```
   Must match OpenGApps package version.

3. **Clear and retry:**
   ```bash
   docker-compose down
   docker volume rm android-data
   docker-compose up -d
   # Wait for boot, then retry OpenGApps
   ```

4. **Manual installation:**
   ```bash
   adb push gapps/open_gapps.zip /sdcard/
   adb shell
   su
   mount -o rw,remount /system
   unzip -o /sdcard/open_gapps.zip -d /system
   chmod -R 755 /system/priv-app
   reboot
   ```

---

## Web UI Accessibility Errors

### Error: "Web UI not accessible"

**Symptoms:**
- Cannot access http://localhost:8080
- Connection refused or timeout
- scrcpy-web container not responding

**Solutions:**

1. **Check container status:**
   ```bash
   docker ps | grep scrcpy-web
   docker logs scrcpy-web
   ```

2. **Verify port forwarding:**
   - Go to Codespaces "Ports" tab
   - Ensure port 8080 is listed and forwarded
   - Click globe icon to open

3. **Restart scrcpy-web:**
   ```bash
   docker-compose restart scrcpy-web
   bash scripts/check-webui.sh 8080
   ```

4. **Check ADB connection from scrcpy-web:**
   ```bash
   docker exec scrcpy-web adb devices
   ```
   Should show redroid device.

5. **Manual port forward:**
   ```bash
   gh codespace ports forward 8080:8080
   ```

6. **Check firewall:**
   ```bash
   sudo ufw status
   ```

---

## Persistence Volume Errors

### Error: "Volume mount failed"

**Symptoms:**
- redroid container fails to start
- Error about volume mounting

**Solutions:**

1. **Check volume exists:**
   ```bash
   docker volume ls | grep android-data
   ```

2. **Inspect volume:**
   ```bash
   docker volume inspect android-data
   ```

3. **Remove and recreate:**
   ```bash
   docker-compose down
   docker volume rm android-data
   docker volume create android-data
   docker-compose up -d
   ```

4. **Check disk space:**
   ```bash
   df -h
   ```

### Data Not Persisting

**Symptoms:**
- Installed apps disappear after restart
- Settings reset after restart

**Solutions:**

1. **Verify volume mount:**
   ```bash
   docker inspect redroid | grep -A 10 Mounts
   ```
   Should show `/data` mounted to `android-data` volume.

2. **Check volume driver:**
   ```bash
   docker volume inspect android-data | grep Driver
   ```
   Should be "local".

3. **Test persistence:**
   ```bash
   # Create test file
   adb shell "echo test > /data/test.txt"
   
   # Restart container
   docker-compose restart redroid
   
   # Wait for boot
   bash scripts/wait-for-android.sh 5555 300
   
   # Check file exists
   adb shell "cat /data/test.txt"
   ```

---

## Performance Issues

### Slow Performance

**Symptoms:**
- Laggy UI
- Slow app launches
- High CPU usage

**Solutions:**

1. **Check resource usage:**
   ```bash
   docker stats
   ```

2. **Upgrade Codespace:**
   - Use 4-core instead of 2-core
   - Increase RAM allocation

3. **Reduce screen resolution:**
   Edit `docker-compose.yml`:
   ```yaml
   environment:
     - REDROID_WIDTH=480
     - REDROID_HEIGHT=800
   ```

4. **Close unused apps:**
   ```bash
   adb shell am force-stop <package_name>
   ```

5. **Clear cache:**
   ```bash
   adb shell pm clear <package_name>
   ```

### High Startup Time

**Solutions:**

1. **Use cached images:**
   - Images are cached after first pull
   - Subsequent starts should be faster

2. **Skip optional installations:**
   - Don't install OpenGApps if not needed
   - Minimize custom APKs

3. **Pre-download files:**
   - Have Magisk and OpenGApps ready before starting

---

## Getting More Help

If issues persist:

1. **Collect logs:**
   ```bash
   docker logs redroid > redroid.log
   docker logs scrcpy-web > scrcpy.log
   docker-compose logs > compose.log
   ```

2. **Check system info:**
   ```bash
   docker info
   docker version
   adb version
   ```

3. **Open an issue:**
   - Include logs
   - Describe steps to reproduce
   - Mention Codespace configuration

---

## Quick Reference Commands

```bash
# Restart everything
docker-compose restart

# View logs
docker logs redroid
docker logs scrcpy-web

# Connect ADB
adb connect localhost:5555

# Check Android boot
adb shell getprop sys.boot_completed

# Test root
adb shell su -c 'whoami'

# List installed packages
adb shell pm list packages

# Clear all data (destructive!)
docker-compose down
docker volume rm android-data
docker-compose up -d
```
