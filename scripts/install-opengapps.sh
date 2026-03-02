#!/bin/bash

# Install OpenGApps for Google Play Store
# OpenGApps package should be placed in /workspace/gapps/open_gapps.zip

GAPPS_ZIP="/workspace/gapps/open_gapps.zip"

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Installing OpenGApps..."

# Check if OpenGApps package exists
if [ ! -f "$GAPPS_ZIP" ]; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: OpenGApps package not found at $GAPPS_ZIP"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Please download OpenGApps from https://opengapps.org/"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Required: Android 13, x86_64, pico or nano variant"
    exit 1
fi

# Get Android version from device
ANDROID_VERSION=$(adb -s localhost:5555 shell getprop ro.build.version.release 2>/dev/null | tr -d '\r')
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Detected Android version: $ANDROID_VERSION"

# Push GApps to device
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Pushing OpenGApps package to device..."
if ! adb -s localhost:5555 push "$GAPPS_ZIP" /sdcard/open_gapps.zip > /dev/null 2>&1; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Failed to push OpenGApps to device"
    exit 1
fi

# Extract and install GApps
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Extracting OpenGApps to /system..."
adb -s localhost:5555 shell "su -c 'mount -o rw,remount /system'" 2>/dev/null
adb -s localhost:5555 shell "su -c 'unzip -o /sdcard/open_gapps.zip -d /system'" 2>/dev/null

# Set permissions
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Setting permissions..."
adb -s localhost:5555 shell "su -c 'chmod -R 755 /system/priv-app'" 2>/dev/null
adb -s localhost:5555 shell "su -c 'chmod -R 755 /system/app'" 2>/dev/null

# Reboot device
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Rebooting device to apply changes..."
adb -s localhost:5555 reboot

# Wait for reboot
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Waiting for device to reboot..."
sleep 30

# Wait for boot to complete
if ! bash /workspace/scripts/wait-for-android.sh 5555 300; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Device failed to boot after OpenGApps installation"
    exit 1
fi

echo "[$(date +'%Y-%m-%d %H:%M:%S')] OpenGApps installed successfully"
exit 0
