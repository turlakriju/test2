# Rooted Android Environment in GitHub Codespaces

A complete containerized rooted Android environment that runs inside GitHub Codespaces, providing a fully functional virtual Android device accessible through your web browser.

## Features

- 🤖 **Android 13** running in Docker via redroid
- 🔓 **Root Access** via Magisk
- 🛍️ **Google Play Store** via OpenGApps
- 🌐 **Web-Based UI** via scrcpy-web (no local software needed)
- 💾 **Persistent Storage** across container restarts
- 🚀 **Automated Setup** with one-click deployment
- 🔧 **ADB Access** for development and testing

## Quick Start

### 1. Open in GitHub Codespaces

Click the button below or create a new Codespace from this repository:

[![Open in GitHub Codespaces](https://github.com/codespaces/badge.svg)](https://codespaces.new)

### 2. Wait for Setup

The setup process runs automatically and takes 5-10 minutes:
- Docker containers are started
- Android boots up
- Magisk is installed (if APK provided)
- OpenGApps is installed (if package provided)
- Custom APKs are installed (if any)

### 3. Access the Android Device

Once setup completes, you'll see:
```
========================================
System is READY!
========================================
Access Web UI at: http://localhost:8080
ADB available at: localhost:5555
```

Click the port 8080 notification or go to the Ports tab to access the web interface.

## Prerequisites

### Required Downloads

Before starting, download these files and place them in the appropriate directories:

#### 1. Magisk APK (for root access)
- Download from: https://github.com/topjohnwu/Magisk/releases
- Version: 25.0 or later
- Place as: `magisk/Magisk.apk`

#### 2. OpenGApps Package (for Play Store)
- Download from: https://opengapps.org/
- Platform: **x86_64**
- Android: **13.0**
- Variant: **pico** or **nano**
- Place as: `gapps/open_gapps.zip`

#### 3. Custom APKs (optional)
- Place any APK files in `apks/` directory
- They will be installed automatically

## Architecture

```
┌─────────────────────────────────────┐
│   GitHub Codespace (Ubuntu)         │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Docker Engine               │  │
│  │                              │  │
│  │  ┌────────────────────────┐  │  │
│  │  │  redroid Container     │  │  │
│  │  │  (Android 13)          │  │  │
│  │  │  - Magisk (root)       │  │  │
│  │  │  - OpenGApps           │  │  │
│  │  │  - Custom APKs         │  │  │
│  │  └────────────────────────┘  │  │
│  │                              │  │
│  │  ┌────────────────────────┐  │  │
│  │  │  scrcpy-web Container  │  │  │
│  │  │  (Web UI)              │  │  │
│  │  └────────────────────────┘  │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
         │                    │
         │ Port 8080          │ Port 5555
         │ (Web UI)           │ (ADB)
         ▼                    ▼
    Your Browser         ADB Client
```

## Usage

### Accessing the Web UI

1. Go to the **Ports** tab in Codespaces
2. Click the globe icon next to port 8080
3. Interact with Android using your mouse as a touchscreen

### Using ADB

Connect to the Android device via ADB:

```bash
adb connect localhost:5555
adb devices
adb shell
```

### Verifying Root Access

```bash
adb shell su -c 'whoami'
# Should output: root
```

### Installing Additional APKs

```bash
adb install -r /path/to/app.apk
```

### Accessing Play Store

1. Open the web UI
2. Find the Play Store icon in the app drawer
3. Sign in with your Google account
4. Download and install apps

## Configuration

### Docker Compose Services

The `docker-compose.yml` defines two services:

- **redroid**: Android container with persistent storage
- **scrcpy-web**: Web-based interface for Android

### DevContainer Settings

The `.devcontainer/devcontainer.json` configures:

- Docker-in-Docker support
- Port forwarding (8080, 5555)
- Automated setup script execution

### Resource Allocation

- **redroid**: 2-4 GB RAM, 2-4 vCPUs
- **scrcpy-web**: 512 MB RAM
- **Storage**: 10-15 GB for Android data

## Troubleshooting

### Android Boot Timeout

If Android fails to boot within 300 seconds:

```bash
# Check container logs
docker logs redroid

# Restart the container
docker-compose restart redroid
```

### Web UI Not Accessible

```bash
# Check scrcpy-web logs
docker logs scrcpy-web

# Restart the service
docker-compose restart scrcpy-web
```

### Magisk Installation Failed

- Ensure `magisk/Magisk.apk` exists
- Check the APK is not corrupted
- Verify redroid is running in privileged mode

### OpenGApps Installation Failed

- Ensure `gapps/open_gapps.zip` matches Android 13
- Verify the package is x86_64 architecture
- Check sufficient storage space

### APK Installation Failed

```bash
# Check APK signature
apksigner verify apks/YourApp.apk

# Install manually
adb install -r apks/YourApp.apk
```

## Performance

### Startup Times

- **Cold start** (first time): 8-10 minutes
- **Warm start** (cached images): 2-3 minutes
- **Container restart**: <2 minutes

### Optimization Tips

- Use pico/nano OpenGApps variant
- Limit screen resolution (default: 720x1280)
- Close unused apps in Android
- Use 4 vCPU Codespace for better performance

## Security Considerations

- Containers run in isolated Docker network
- ADB access restricted to localhost
- Web UI protected by GitHub Codespaces authentication
- APK signature verification enabled
- Root access logged through Magisk

## Version Compatibility

| Component | Minimum | Recommended |
|-----------|---------|-------------|
| Docker | 20.10 | 24.0+ |
| Docker Compose | 2.0 | 2.20+ |
| redroid | 13.0.0 | 13.0.0-latest |
| Magisk | 25.0 | 26.0+ |
| ADB | 30.0 | 34.0+ |

## File Structure

```
.
├── .devcontainer/
│   ├── devcontainer.json    # Codespace configuration
│   └── setup.sh             # Main setup script
├── scripts/
│   ├── check-docker.sh      # Docker verification
│   ├── wait-for-android.sh  # Boot monitoring
│   ├── check-webui.sh       # Web UI health check
│   ├── install-magisk.sh    # Magisk installation
│   ├── install-opengapps.sh # OpenGApps installation
│   └── install-apks.sh      # Custom APK installation
├── magisk/
│   ├── README.md
│   └── Magisk.apk           # (download separately)
├── gapps/
│   ├── README.md
│   └── open_gapps.zip       # (download separately)
├── apks/
│   ├── README.md
│   └── *.apk                # (optional custom APKs)
├── docker-compose.yml       # Service orchestration
├── .gitignore
└── README.md
```

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests.

## License

This project is provided as-is for educational and development purposes.

## Acknowledgments

- [redroid](https://github.com/remote-android/redroid-doc) - Remote Android
- [scrcpy](https://github.com/Genymobile/scrcpy) - Screen mirroring
- [Magisk](https://github.com/topjohnwu/Magisk) - Root solution
- [OpenGApps](https://opengapps.org/) - Google Apps packages

## Support

For issues and questions:
- Check the [Troubleshooting](#troubleshooting) section
- Review container logs: `docker logs redroid` or `docker logs scrcpy-web`
- Open an issue on GitHub

---

**Note**: This setup is intended for development and testing purposes. Performance may vary based on Codespace resources and network conditions.
