#!/bin/bash

# Install Magisk for root access
# Magisk APK should be placed in /workspace/magisk/Magisk.apk

MAGISK_APK="/workspace/magisk/Magisk.apk"

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Installing Magisk..."

# Check if Magisk APK exists
if [ ! -f "$MAGISK_APK" ]; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Magisk APK not found at $MAGISK_APK"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Please download Magisk APK from https://github.com/topjohnwu/Magisk/releases"
    exit 1
fi

# Install Magisk APK
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Installing Magisk APK..."
if ! adb -s localhost:5555 install -r "$MAGISK_APK" 2>&1 | grep -q "Success"; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Magisk APK installation failed"
    exit 1
fi

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Magisk APK installed successfully"

# Note: In redroid, root access is typically available by default in privileged mode
# We verify root access is working
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Verifying root access..."
ROOT_CHECK=$(adb -s localhost:5555 shell "su -c 'id'" 2>/dev/null | grep -o "uid=0")

if [ "$ROOT_CHECK" = "uid=0" ]; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Root access verified (uid=0)"
    exit 0
else
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] WARNING: Root verification failed"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Root may still be available - redroid runs in privileged mode"
    exit 0
fi
