# Architecture Documentation

This document provides a detailed overview of the system architecture, components, data flow, security model, and performance characteristics.

## System Overview

The Rooted Android Codespace is a containerized Android environment designed to run in GitHub Codespaces. It provides developers with a fully functional, rooted Android device accessible through a web browser, eliminating the need for local hardware or complex setup procedures.

### Design Goals

1. **Zero Local Setup**: Everything runs in the cloud
2. **Web Accessibility**: No client software required
3. **Root Access**: Full system control for testing
4. **Persistence**: Data survives container restarts
5. **Automation**: One-click deployment

## Component Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                    GitHub Codespace (Ubuntu)                 │
│                                                              │
│  ┌────────────────────────────────────────────────────────┐ │
│  │                    Docker Engine                        │ │
│  │                                                         │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │           redroid Container                       │  │ │
│  │  │  ┌────────────────────────────────────────────┐  │  │ │
│  │  │  │         Android 13 System                  │  │  │ │
│  │  │  │  - Kernel (Linux)                          │  │  │ │
│  │  │  │  - Android Framework                       │  │  │ │
│  │  │  │  - System Services                         │  │  │ │
│  │  │  └────────────────────────────────────────────┘  │  │ │
│  │  │  ┌────────────────────────────────────────────┐  │  │ │
│  │  │  │         Installed Applications             │  │  │ │
│  │  │  │  - Magisk (Root Manager)                   │  │  │ │
│  │  │  │  - Google Play Store (OpenGApps)           │  │  │ │
│  │  │  │  - Google Play Services                    │  │  │ │
│  │  │  │  - Custom APKs                             │  │  │ │
│  │  │  └────────────────────────────────────────────┘  │  │ │
│  │  │  ┌────────────────────────────────────────────┐  │  │ │
│  │  │  │         ADB Server (Port 5555)             │  │  │ │
│  │  │  └────────────────────────────────────────────┘  │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  │                          │                              │ │
│  │                          │ ADB Protocol                 │ │
│  │                          ▼                              │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │           scrcpy-web Container                    │  │ │
│  │  │  ┌────────────────────────────────────────────┐  │  │ │
│  │  │  │         scrcpy Server                      │  │  │ │
│  │  │  │  - Screen Capture                          │  │  │ │
│  │  │  │  - Input Injection                         │  │  │ │
│  │  │  │  - Video Encoding (H.264)                  │  │  │ │
│  │  │  └────────────────────────────────────────────┘  │  │ │
│  │  │  ┌────────────────────────────────────────────┐  │  │ │
│  │  │  │         Web Server (Port 8080)             │  │  │ │
│  │  │  │  - HTTP/WebSocket Server                   │  │  │ │
│  │  │  │  - Video Streaming                         │  │  │ │
│  │  │  │  - Input Event Handling                    │  │  │ │
│  │  │  └────────────────────────────────────────────┘  │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  │                                                         │ │
│  │  ┌──────────────────────────────────────────────────┐  │ │
│  │  │         Docker Volume: android-data               │  │ │
│  │  │  - /data (Android user data)                      │  │ │
│  │  │  - Installed apps                                 │  │ │
│  │  │  - User settings                                  │  │ │
│  │  │  - Magisk configuration                           │  │ │
│  │  └──────────────────────────────────────────────────┘  │ │
│  └────────────────────────────────────────────────────────┘ │
│                          │                    │              │
│                          │ Port 8080          │ Port 5555    │
│                          │ (Web UI)           │ (ADB)        │
└──────────────────────────┼────────────────────┼──────────────┘
                           │                    │
                           │ HTTPS              │ TCP
                           │ (GitHub Auth)      │ (Forwarded)
                           ▼                    ▼
                    ┌──────────────┐    ┌──────────────┐
                    │ User Browser │    │  ADB Client  │
                    └──────────────┘    └──────────────┘
```

### Component Details

#### 1. GitHub Codespace Host

**Purpose**: Provides the cloud-based development environment

**Responsibilities**:
- Run Ubuntu Linux container
- Provide Docker-in-Docker capability
- Forward ports to external access
- Manage authentication and security

**Configuration**: `.devcontainer/devcontainer.json`

#### 2. Docker Engine

**Purpose**: Container runtime for Android and Web UI

**Responsibilities**:
- Manage container lifecycle
- Provide networking between containers
- Manage persistent volumes
- Resource allocation and isolation

**Configuration**: `docker-compose.yml`

#### 3. redroid Container

**Purpose**: Run Android operating system in containerized environment

**Technology**: redroid (Remote Android) - Docker-based Android runtime

**Key Features**:
- No KVM requirement (software rendering)
- Privileged mode for root access
- ADB server on port 5555
- Persistent data volume

**Environment Variables**:
- `REDROID_GPU_MODE=guest`: Software rendering
- `REDROID_WIDTH=720`: Screen width
- `REDROID_HEIGHT=1280`: Screen height
- `REDROID_DPI=240`: Screen density

**Resource Requirements**:
- RAM: 2-4 GB
- CPU: 2-4 vCPUs
- Storage: 10-15 GB

#### 4. scrcpy-web Container

**Purpose**: Provide web-based interface to Android device

**Technology**: scrcpy-web - Web wrapper for scrcpy screen mirroring

**Key Features**:
- Real-time screen streaming
- Touch input forwarding
- Low-latency communication
- WebSocket-based protocol

**Dependencies**:
- Requires redroid container running
- Connects via ADB to localhost:5555

**Resource Requirements**:
- RAM: 512 MB
- CPU: 1 vCPU

#### 5. Persistent Volume (android-data)

**Purpose**: Store Android data across container restarts

**Mount Point**: `/data` in redroid container

**Contents**:
- Android user data
- Installed applications
- System settings
- Magisk configuration
- App data and caches

**Driver**: local (Docker volume)

## Data Flow

### Initialization Flow

```
1. Codespace Created
   ↓
2. DevContainer Loads
   ↓
3. Docker-in-Docker Feature Activated
   ↓
4. setup.sh Executed
   ↓
5. Docker Engine Verified
   ↓
6. ADB Tools Installed
   ↓
7. Docker Images Pulled
   ├─ redroid/redroid:13.0.0-latest
   └─ pierlo1/scrcpy-web:latest
   ↓
8. Docker Compose Started
   ├─ android-data Volume Created
   ├─ redroid Container Started
   │  ↓
   │  Android System Boots
   │  ↓
   │  ADB Server Starts (Port 5555)
   │  ↓
   │  sys.boot_completed = 1
   └─ scrcpy-web Container Started
      ↓
      Connects to redroid via ADB
      ↓
      Web Server Starts (Port 8080)
   ↓
9. Magisk Installed (if APK present)
   ↓
10. OpenGApps Installed (if package present)
    ↓
    Device Reboots
    ↓
    Wait for Boot Complete
   ↓
11. Custom APKs Installed
   ↓
12. Web UI Verified
   ↓
13. System Ready
```

### User Interaction Flow

#### Web UI Interaction

```
User Browser
   │
   │ HTTPS Request
   ▼
GitHub Codespaces Port Forwarding
   │
   │ HTTP
   ▼
scrcpy-web Container (Port 8080)
   │
   │ WebSocket Connection
   ▼
scrcpy Server
   │
   ├─ Screen Capture ──────────────┐
   │  │                            │
   │  │ ADB Protocol               │ Video Stream
   │  ▼                            │
   │  redroid Container            │
   │  │                            │
   │  │ Android Display Buffer     │
   │  └────────────────────────────┘
   │                               │
   │                               │ H.264 Encoded
   │                               ▼
   │                          Web Server
   │                               │
   │                               │ WebSocket
   │                               ▼
   │                          User Browser
   │
   └─ Input Events ────────────────┐
      │                            │
      │ Touch/Click from Browser   │
      ▼                            │
   Web Server                      │
      │                            │
      │ WebSocket                  │
      ▼                            │
   scrcpy Server                   │
      │                            │
      │ ADB Protocol               │
      ▼                            │
   redroid Container               │
      │                            │
      │ Android Input System       │
      └────────────────────────────┘
```

#### ADB Interaction

```
ADB Client (Local)
   │
   │ TCP Connection
   ▼
GitHub Codespaces Port Forwarding (Port 5555)
   │
   │ TCP
   ▼
redroid Container
   │
   │ ADB Protocol
   ▼
Android Debug Bridge Server
   │
   ├─ Shell Commands
   ├─ APK Installation
   ├─ File Transfer
   └─ System Properties
```

## Security Model

### Container Isolation

**Network Isolation**:
- Containers run in isolated Docker network
- Only exposed ports are accessible externally
- Inter-container communication via Docker DNS

**Privilege Separation**:
- redroid runs in privileged mode (required for Android)
- scrcpy-web runs in unprivileged mode
- Host system protected by Docker isolation

### Access Control

**Web UI Access**:
- Protected by GitHub Codespaces authentication
- HTTPS encryption for all traffic
- Session-based access control

**ADB Access**:
- Restricted to localhost by default
- Port forwarding controlled by Codespaces
- No external direct access

**Root Access**:
- Managed by Magisk
- Per-app permission prompts
- Audit logging enabled

### Data Security

**Persistent Data**:
- Stored in Docker volume (local driver)
- Isolated from other containers
- Deleted when Codespace is removed

**Secrets Management**:
- Environment variables for sensitive config
- No hardcoded credentials
- GitHub Codespaces secrets integration

**APK Verification**:
- Signature verification before installation
- Reject unsigned or tampered APKs
- Log all installation attempts

## Performance Characteristics

### Startup Performance

| Phase | Cold Start | Warm Start | Restart |
|-------|-----------|-----------|---------|
| Docker Image Pull | 3-5 min | 0 min (cached) | 0 min |
| Android Boot | 2-3 min | 2-3 min | 1-2 min |
| Magisk Install | 30 sec | 30 sec | 0 sec |
| OpenGApps Install | 2-3 min | 2-3 min | 0 sec |
| APK Install | 10-30 sec | 10-30 sec | 0 sec |
| **Total** | **8-12 min** | **5-7 min** | **1-2 min** |

### Runtime Performance

**Screen Streaming**:
- Target: 30 FPS minimum
- Actual: 20-40 FPS (depends on network)
- Latency: 50-150ms (depends on network)

**Input Latency**:
- Target: <100ms
- Actual: 50-200ms (depends on network)

**Resource Usage**:
- CPU: 30-60% of allocated vCPUs
- RAM: 2-3 GB for redroid, 200-400 MB for scrcpy-web
- Network: 1-5 Mbps for video streaming

### Optimization Strategies

1. **Image Caching**: Docker images cached after first pull
2. **Volume Persistence**: Android data persists across restarts
3. **Software Rendering**: Optimized for CPU-only environments
4. **Resolution Limiting**: 720p default to reduce CPU load
5. **Parallel Operations**: Independent setup tasks run concurrently

## Scalability Considerations

### Single User

- One Codespace per user
- One Android instance per Codespace
- Suitable for development and testing

### Multiple Users

- Each user needs separate Codespace
- No shared Android instances
- Resource multiplication: N users = N × resources

### Resource Limits

**Per Codespace**:
- Max 32 GB RAM (GitHub limit)
- Max 8 vCPUs (GitHub limit)
- Max 1 Android instance recommended

**Theoretical Maximum**:
- Could run multiple Android instances
- Not recommended due to resource constraints
- Better to use separate Codespaces

## Technology Stack

### Core Technologies

- **Host OS**: Ubuntu Linux (GitHub Codespaces)
- **Container Runtime**: Docker 20.10+
- **Orchestration**: Docker Compose 2.0+
- **Android Runtime**: redroid 13.0.0
- **Screen Mirroring**: scrcpy-web
- **Root Management**: Magisk 25.0+
- **Google Apps**: OpenGApps (pico/nano)

### Development Tools

- **ADB**: Android Debug Bridge 30.0+
- **Shell**: Bash 4.0+
- **Package Manager**: apt (Ubuntu)

### Protocols

- **ADB Protocol**: Android Debug Bridge
- **HTTP/HTTPS**: Web UI access
- **WebSocket**: Real-time screen streaming
- **TCP**: Port forwarding

## Deployment Model

### GitHub Codespaces

**Advantages**:
- Zero local setup
- Cloud-based resources
- Built-in authentication
- Port forwarding
- VS Code integration

**Limitations**:
- Requires GitHub account
- Usage limits (free tier)
- Network latency
- No GPU acceleration

### Alternative Deployments

**Local Docker**:
- Run docker-compose.yml locally
- Requires Docker Desktop
- Better performance (no network latency)
- Requires local resources

**Cloud VMs**:
- Deploy to AWS, GCP, Azure
- Requires manual setup
- More control over resources
- Additional cost

## Maintenance and Updates

### Component Updates

**Docker Images**:
```bash
docker pull redroid/redroid:13.0.0-latest
docker pull pierlo1/scrcpy-web:latest
docker-compose up -d
```

**Magisk**:
- Download new APK
- Replace `magisk/Magisk.apk`
- Run `scripts/install-magisk.sh`

**OpenGApps**:
- Download new package
- Replace `gapps/open_gapps.zip`
- Run `scripts/install-opengapps.sh`

### Backup and Restore

**Backup Android Data**:
```bash
docker run --rm -v android-data:/data -v $(pwd):/backup \
  ubuntu tar czf /backup/android-backup.tar.gz /data
```

**Restore Android Data**:
```bash
docker run --rm -v android-data:/data -v $(pwd):/backup \
  ubuntu tar xzf /backup/android-backup.tar.gz -C /
```

## Future Enhancements

### Potential Improvements

1. **GPU Acceleration**: Use GPU passthrough if available
2. **Multiple Android Versions**: Support Android 11, 12, 14
3. **ARM Translation**: Better ARM app compatibility
4. **Snapshot Support**: Quick restore to known states
5. **Automated Testing**: CI/CD integration
6. **Multi-Device**: Run multiple Android instances
7. **Custom ROMs**: Support for LineageOS, etc.

### Known Limitations

1. **No Hardware Sensors**: GPS, accelerometer, etc.
2. **No Camera**: Virtual camera not implemented
3. **No Bluetooth**: Not supported in containers
4. **No Phone Calls**: Telephony not available
5. **Performance**: Slower than native hardware
6. **Network Latency**: Depends on internet connection

---

## References

- [redroid Documentation](https://github.com/remote-android/redroid-doc)
- [scrcpy Documentation](https://github.com/Genymobile/scrcpy)
- [Docker Documentation](https://docs.docker.com/)
- [GitHub Codespaces Documentation](https://docs.github.com/en/codespaces)
- [Magisk Documentation](https://topjohnwu.github.io/Magisk/)
- [OpenGApps Documentation](https://github.com/opengapps/opengapps/wiki)
