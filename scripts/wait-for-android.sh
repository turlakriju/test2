#!/bin/bash

# Wait for Android to fully boot
# Usage: wait-for-android.sh <adb_port> <timeout_seconds>

ADB_PORT=${1:-5555}
TIMEOUT=${2:-300}

START_TIME=$(date +%s)
TIMEOUT_MS=$((TIMEOUT * 1000))

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Waiting for Android boot on port $ADB_PORT (timeout: ${TIMEOUT}s)..."

while true; do
    CURRENT_TIME=$(date +%s)
    ELAPSED=$((CURRENT_TIME - START_TIME))
    
    if [ $ELAPSED -ge $TIMEOUT ]; then
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Boot timeout after ${TIMEOUT} seconds"
        exit 1
    fi
    
    # Try to connect to ADB
    if adb connect localhost:$ADB_PORT > /dev/null 2>&1; then
        # Check boot completion property
        BOOT_COMPLETE=$(adb -s localhost:$ADB_PORT shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
        
        if [ "$BOOT_COMPLETE" = "1" ]; then
            echo "[$(date +'%Y-%m-%d %H:%M:%S')] Android boot completed successfully"
            exit 0
        fi
    fi
    
    # Wait 2 seconds before retry
    sleep 2
done
