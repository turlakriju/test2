#!/bin/bash
set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Logging function
log() {
    echo -e "[$(date +'%Y-%m-%d %H:%M:%S')] $1"
}

log_error() {
    echo -e "${RED}[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: $1${NC}"
}

log_success() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')] SUCCESS: $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}[$(date +'%Y-%m-%d %H:%M:%S')] WARNING: $1${NC}"
}

log "Starting rooted Android Codespace setup..."

# Check Docker engine availability
log "Checking Docker engine..."
if ! bash scripts/check-docker.sh; then
    log_error "Docker engine not available"
    exit 1
fi
log_success "Docker engine is available"

# Install ADB tools
log "Installing ADB tools..."
apt-get update -qq
apt-get install -y android-tools-adb curl unzip > /dev/null 2>&1
log_success "ADB tools installed"

# Pull Docker images
log "Pulling Docker images (this may take a few minutes)..."
docker pull redroid/redroid:13.0.0-latest
docker pull pierlo1/scrcpy-web:latest
log_success "Docker images pulled"

# Start Docker Compose services
log "Starting Docker Compose services..."
cd /workspace
docker-compose up -d
log_success "Docker Compose services started"

# Wait for Android to boot
log "Waiting for Android to boot (timeout: 300 seconds)..."
if ! bash scripts/wait-for-android.sh 5555 300; then
    log_error "Android boot timeout"
    log "Container logs:"
    docker logs redroid
    exit 1
fi
log_success "Android booted successfully"

# Install Magisk for root access
log "Installing Magisk..."
if bash scripts/install-magisk.sh; then
    log_success "Magisk installed and root access verified"
else
    log_warning "Magisk installation failed - continuing without root"
fi

# Install OpenGApps
log "Installing OpenGApps..."
if bash scripts/install-opengapps.sh; then
    log_success "OpenGApps installed successfully"
else
    log_warning "OpenGApps installation failed - continuing without Play Store"
fi

# Install custom APKs
log "Installing custom APKs..."
if bash scripts/install-apks.sh; then
    log_success "Custom APKs installed"
else
    log_warning "Some APK installations may have failed"
fi

# Check Web UI accessibility
log "Checking Web UI accessibility..."
if ! bash scripts/check-webui.sh 8080; then
    log_error "Web UI not accessible"
    log "scrcpy-web logs:"
    docker logs scrcpy-web
    exit 1
fi
log_success "Web UI is accessible"

# Final status
log_success "========================================="
log_success "System is READY!"
log_success "========================================="
log "Access Web UI at: http://localhost:8080"
log "ADB available at: localhost:5555"
log ""
log "To connect via ADB:"
log "  adb connect localhost:5555"
log ""
log "To verify root access:"
log "  adb shell su -c 'whoami'"
log ""
log "Enjoy your rooted Android environment!"
