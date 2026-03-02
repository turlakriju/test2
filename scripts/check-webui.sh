#!/bin/bash

# Check Web UI accessibility
# Usage: check-webui.sh <port>

PORT=${1:-8080}
MAX_RETRIES=10
RETRY_DELAY=2

echo "[$(date +'%Y-%m-%d %H:%M:%S')] Checking Web UI accessibility on port $PORT..."

for i in $(seq 1 $MAX_RETRIES); do
    if curl -f -s http://localhost:$PORT > /dev/null 2>&1; then
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] Web UI is accessible"
        exit 0
    fi
    
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Attempt $i/$MAX_RETRIES failed, retrying in ${RETRY_DELAY}s..."
    sleep $RETRY_DELAY
done

echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: Web UI not accessible after $MAX_RETRIES attempts"
exit 1
