# Custom APKs

Place any custom APK files in this directory for automatic installation during setup.

## Usage

1. Copy your APK files to this directory
2. APKs will be installed in alphabetical order
3. Installation happens after Magisk and OpenGApps

## Example

```
apks/
├── Chrome.apk
├── MyApp.apk
└── TestApp.apk
```

## Installation Behavior

- APKs are installed with the `-r` flag (allows reinstallation)
- Each APK has 3 retry attempts with 1-second delays
- Failed installations are logged but don't stop the setup process

## Supported Formats

- Standard Android APK files (.apk extension)
- Both ARM and x86 architectures supported (redroid translates)

## Notes

- Large APK files should be excluded from git (already in .gitignore)
- APK signature verification is performed before installation
- Installation order is preserved based on filename sorting
