# macOS Packaging Documentation

## 🍎 Overview

Video Downloader can be packaged as a native macOS DMG installer, providing a familiar installation experience for macOS users. While still experimental, this enables distribution outside the Linux ecosystem.

## 📦 Package Types

### 1. DMG Installer Package
- **File**: `VideoDownloader-VERSION.dmg`
- **Contents**: Complete app bundle with dependencies
- **Installation**: Drag-and-drop to Applications
- **Target**: End users wanting easy installation

### 2. Simple Development Build
- **File**: Executable script wrapper
- **Contents**: Minimal build for testing
- **Installation**: Run directly from build directory
- **Target**: Developers and testers

## 🛠️ Build Process

### Prerequisites Setup
```bash
# Run the setup script (one-time)
./macos/setup-macos.sh

# Or manual setup
brew install python3 git meson ninja pkg-config gettext
brew install gtk4 libadwaita gobject-introspection pygobject3
brew install gtk+3 ffmpeg yt-dlp librsvg
pip3 install --user pygobject pyxattr yt-dlp[default] mutagen pycryptodomex websockets brotli
```

### Build Commands
```bash
# Quick development build
./macos/build-simple.sh

# Full DMG package
./macos/build-dmg.sh
```

## 📋 File Structure

### DMG Contents
```
VideoDownloader-0.12.26.dmg
├── VideoDownloader.app/          # Main application bundle
│   ├── Contents/
│   │   ├── Info.plist            # App metadata and configuration
│   │   ├── MacOS/
│   │   │   └── VideoDownloader   # Launcher script
│   │   ├── Resources/            # Application files and resources
│   │   │   ├── bin/              # Executable binaries
│   │   │   ├── share/            # Schemas, icons, translations
│   │   │   └── lib/              # Bundled Python packages
│   │   └── Frameworks/           # (Reserved for native libraries)
└── Applications@                 # Symlink for easy installation
```

### Info.plist Configuration
```xml
<key>CFBundleIdentifier</key>
<string>com.github.unrud.VideoDownloader</string>
<key>CFBundleName</key>
<string>Video Downloader</string>
<key>LSMinimumSystemVersion</key>
<string>11.0</string>
<key>LSApplicationCategoryType</key>
<string>public.app-category.utilities</string>
```

## 🔧 Technical Implementation

### App Bundle Architecture
```mermaid
graph TD
    DMG[DMG File] --> Bundle[VideoDownloader.app]
    Bundle --> Info[Info.plist]
    Bundle --> Launcher[MacOS/VideoDownloader]
    Bundle --> Resources[Resources/]
    
    Resources --> Bin[bin/video-downloader]
    Resources --> Share[share/schemas+icons]
    Resources --> Lib[lib/python-packages]
    
    Launcher --> Env[Environment Setup]
    Launcher --> Python[Python Execution]
    
    Env --> GTK[GTK/GI Paths]
    Env --> Homebrew[Homebrew Libraries]
```

### Launcher Script
The launcher script (`MacOS/VideoDownloader`) handles:
- Environment variable setup
- Library path configuration
- Python module path management
- Theme and resource configuration

```bash
# Key environment variables
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_THEME="Adwaita"
export PYTHONPATH="$RESOURCES_DIR/lib/python3.11/site-packages:$PYTHONPATH"
```

## 🎯 Installation Process

### User Installation
1. **Download**: Get DMG file from releases or build locally
2. **Mount**: Double-click DMG to mount disk image
3. **Install**: Drag VideoDownloader.app to Applications folder
4. **Launch**: Open from Applications folder or Spotlight search

### System Requirements
- **macOS 11+**: Big Sur or newer required
- **Architecture**: Universal (Intel + Apple Silicon)
- **Dependencies**: Bundled in app or via Homebrew
- **Permissions**: Network access for downloads

## 🔒 Security Considerations

### Code Signing (Optional)
```bash
# Sign app bundle (requires Apple Developer account)
codesign --deep --sign "Developer ID Application: Your Name" VideoDownloader.app

# Verify signature
codesign --verify --deep --strict VideoDownloader.app
spctl -a -v VideoDownloader.app
```

### Notarization (For Distribution)
```bash
# Submit for notarization
xcrun notarytool submit VideoDownloader.dmg \
    --keychain-profile "notarytool-password" \
    --wait

# Staple notarization ticket
xcrun stapler staple VideoDownloader.dmg
```

### Gatekeeper Compatibility
- **Unsigned**: Users must right-click → Open to bypass Gatekeeper
- **Signed**: Runs normally but may show developer warning
- **Notarized**: Full system trust, no warnings

## 🚀 Distribution Strategies

### Direct Distribution
- **GitHub Releases**: Attach DMG to release tags
- **Website Download**: Host DMG files directly
- **CI/CD**: Automated builds via GitHub Actions

### Third-Party Platforms
- **MacPorts**: Community-maintained port
- **Homebrew Cask**: Homebrew formula for GUI apps
- **SetApp**: Subscription app platform

### Future: Mac App Store
- **Requirements**: Sandboxing, entitlements, App Store Review
- **Challenges**: Flatpak/Snap equivalent restrictions
- **Benefits**: Built-in distribution and updates

## 📊 Compatibility Matrix

### macOS Versions
| Version | Status | Notes |
|---------|--------|-------|
| macOS 11 (Big Sur) | ✅ Supported | Minimum required version |
| macOS 12 (Monterey) | ✅ Supported | Full compatibility |
| macOS 13 (Ventura) | ✅ Supported | Full compatibility |
| macOS 14 (Sonoma) | ✅ Supported | Full compatibility |
| macOS 15+ (Future) | 🔄 Expected | Should work with minor updates |

### Architecture Support
| Architecture | Status | Notes |
|--------------|--------|-------|
| Intel x86_64 | ✅ Supported | Via Homebrew Intel |
| Apple Silicon ARM64 | ✅ Supported | Via Homebrew ARM64 |
| Universal Binary | 🔄 Planned | Single app for both architectures |

## 🐛 Known Issues & Limitations

### Current Limitations
- **Theme Integration**: GTK themes don't match native macOS appearance
- **System Integration**: Limited native notifications/services
- **Performance**: Higher memory usage than native apps
- **Dependencies**: Requires Homebrew ecosystem

### Common Issues
1. **PyGObject Import Errors**: Environment variable configuration
2. **GTK Not Found**: Missing Homebrew dependencies
3. **Font Rendering**: Differences from native macOS fonts
4. **File Associations**: Limited URL scheme handling

### Workarounds
```bash
# Fix PyGObject issues
pip3 install --user --no-cache-dir pygobject

# Force GTK theme
export GTK_THEME=Adwaita

# Fix library paths
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
```

## 🔮 Future Improvements

### Short-Term Goals
- **Universal Binary**: Single app for Intel + Apple Silicon
- **Better Theming**: More native-looking appearance
- **Reduced Dependencies**: Bundle more libraries in app
- **Automated Signing**: CI/CD with code signing

### Long-Term Vision
- **Native Notifications**: macOS notification center integration
- **System Services**: macOS services menu integration
- **Mac App Store**: Sandboxed version for App Store
- **Native Performance**: Optimize for macOS-specific features

## 📝 Development Notes

### Build System Integration
The macOS packaging integrates with the existing Meson build system:
- Uses standard Meson build process
- Packages build artifacts into app bundle
- Maintains compatibility with Linux builds

### Dependency Management
- **Homebrew**: Primary dependency source
- **PyPI**: Python package dependencies
- **Bundling**: Selected libraries bundled in app
- **System**: Leverages macOS system frameworks where possible

This macOS packaging solution provides a bridge for Video Downloader to reach macOS users while maintaining the core GTK/Python architecture of the application.
