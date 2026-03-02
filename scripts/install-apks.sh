#!/bin/bash

# Install custom APKs from /workspace/apks directory

APK_DIR="/workspace/apks"
MAX_RETRIES=3
RETRY_DELAY=1

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Installing custom APKs from $APK_DIR..."

# Check if APK directory exists
if [ ! -d "$APK_DIR" ]; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] APK directory not found, skipping custom APK installation"
    exit 0
fi

# Find all APK files
APK_FILES=$(find "$APK_DIR" -name "*.apk" -type f | sort)

if [ -z "$APK_FILES" ]; then
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] No APK files found in $APK_DIR"
    exit 0
fi

# Count APKs
APK_COUNT=$(echo "$APK_FILES" | wc -l)
echo "[$(date +'%Y-%m-%d %H:%M:%S')] Found $APK_COUNT APK file(s) to install"

# Install each APK
INSTALLED=0
FAILED=0

for APK_PATH in $APK_FILES; do
    APK_NAME=$(basename "$APK_PATH")
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Installing $APK_NAME..."
    
    # Retry logic
    SUCCESS=false
    for attempt in $(seq 1 $MAX_RETRIES); do
        if adb -s localhost:5555 install -r "$APK_PATH" 2>&1 | grep -q "Success"; then
            echo "[$(date +'%Y-%m-%d %H:%M:%S')] ✓ $APK_NAME installed successfully"
            INSTALLED=$((INSTALLED + 1))
            SUCCESS=true
            break
        else
            if [ $attempt -lt $MAX_RETRIES ]; then
                echo "[$(date +'%Y-%m-%d %H:%M:%S')] Attempt $attempt failed, retrying in ${RETRY_DELAY}s..."
                sleep $RETRY_DELAY
            fi
        fi
    done
    
    if [ "$SUCCESS" = false ]; then
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] ✗ Failed to install $APK_NAME after $MAX_RETRIES attempts"
        FAILED=$((FAILED + 1))
    fi
done

# Summary
echo "[$(date +'%Y-%m-%d %H:%M:%S')] APK installation complete: $INSTALLED installed, $FAILED failed"

if [ $FAILED -gt 0 ]; then
    exit 1
fi

exit 0
