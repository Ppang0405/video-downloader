# macOS Build Instructions

This directory contains build scripts for creating Video Downloader packages on macOS, including both GTK4/Libadwaita and native Cocoa UI versions.

## 🍎 Single Build Script

### One Script for Everything

The `build-macos.sh` script handles all aspects of macOS building:
- **Dependency installation** (Homebrew packages)
- **Environment setup** (GTK/Python paths)
- **Simple builds** (development/testing)
- **DMG packages** (distribution)

### Quick Start

```bash
# Build DMG package (everything included)
./macos/build-macos.sh

# Quick development build
./macos/build-macos.sh --simple

# Just setup environment
./macos/build-macos.sh --setup-only
```

### Prerequisites

Only requires:
- **macOS 11+** (Big Sur or newer)
- **Xcode Command Line Tools**: `xcode-select --install`

Everything else (Homebrew, dependencies) is installed automatically by the script.

### Build Options

```bash
./macos/build-macos.sh [OPTIONS]

Options:
  --setup-only      Only install dependencies and setup environment
  --simple          Build simple executable (development)
  --dmg             Build full DMG package (default)
  --clean           Clean build directories before building
  --help            Show help message

Examples:
  ./macos/build-macos.sh                # Build DMG package
  ./macos/build-macos.sh --simple       # Quick development build
  ./macos/build-macos.sh --setup-only   # Just setup environment
  ./macos/build-macos.sh --clean --dmg  # Clean build + DMG
```

### Build Output

#### DMG Contents
- **VideoDownloader.app** - Main application bundle
- **Applications symlink** - For easy installation
- **Background image** - Optional DMG styling

#### App Bundle Structure
```
VideoDownloader.app/
├── Contents/
│   ├── Info.plist              # App metadata
│   ├── MacOS/
│   │   └── VideoDownloader     # Launcher script
│   ├── Resources/
│   │   ├── bin/                # Application binary
│   │   ├── share/              # Resources, schemas, icons
│   │   ├── lib/                # Python packages
│   │   └── VideoDownloader.icns # App icon
│   └── Frameworks/             # (Reserved for future use)
```

## 🔧 Manual Installation

### From DMG
1. Download/build the DMG file
2. Double-click to mount the DMG
3. Drag VideoDownloader.app to Applications folder
4. Launch from Applications or Spotlight

### From Source
```bash
# Clone the repository
git clone https://github.com/Unrud/video-downloader.git
cd video-downloader

# Install dependencies (see Prerequisites above)

# Build and install
meson setup builddir --prefix=/usr/local
meson compile -C builddir
sudo meson install -C builddir

# Set up environment
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_THEME=Adwaita

# Run
video-downloader
```

## 🐛 Troubleshooting

### Common Issues

#### "No module named 'gi'" Error
```bash
# Reinstall PyGObject
pip3 uninstall pygobject
pip3 install --user --no-cache-dir pygobject

# Check environment
echo $PKG_CONFIG_PATH
echo $GI_TYPELIB_PATH
```

#### GTK/Libadwaita Not Found
```bash
# Verify installation
pkg-config --modversion gtk4
pkg-config --modversion libadwaita-1

# Reinstall if needed
brew reinstall gtk4 libadwaita
```

#### App Bundle Won't Launch
```bash
# Check launcher script
cat VideoDownloader.app/Contents/MacOS/VideoDownloader

# Test manually
cd VideoDownloader.app/Contents/MacOS
./VideoDownloader
```

#### Missing Icon
```bash
# Install icon generation tools
brew install librsvg

# Manual icon creation
rsvg-convert -w 512 -h 512 data/com.github.unrud.VideoDownloader.svg > icon.png
```

### Environment Variables

#### Required Environment Setup
```bash
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME=Adwaita
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
```

#### For Apple Silicon Macs
```bash
# Use ARM64 architecture
arch -arm64 pip3 install --user pygobject
arch -arm64 brew install gtk4 libadwaita
```

## 📋 Build Script Details

### build-dmg.sh
- **Purpose**: Creates production-ready DMG installer
- **Features**: 
  - Complete app bundle with all dependencies
  - Icon generation from SVG
  - DMG with Applications symlink
  - Code signing ready (with modifications)
- **Output**: `VideoDownloader-VERSION.dmg`

### build-simple.sh
- **Purpose**: Quick development builds
- **Features**:
  - Simple executable wrapper
  - Minimal dependencies
  - Fast iteration
- **Output**: `video-downloader-macos` launcher script

## 🚀 Distribution

### DMG Distribution
1. Build DMG using `build-dmg.sh`
2. Test on clean macOS system
3. Optionally code sign for distribution
4. Upload to distribution platform

### Code Signing (Optional)
```bash
# Sign the app bundle (requires Apple Developer account)
codesign --deep --sign "Developer ID Application: Your Name" VideoDownloader.app

# Sign the DMG
codesign --sign "Developer ID Application: Your Name" VideoDownloader.dmg

# Verify signatures
codesign --verify --deep --strict VideoDownloader.app
spctl -a -v VideoDownloader.app
```

### Notarization (Optional)
For distribution outside the Mac App Store:
```bash
# Upload for notarization (requires Apple Developer account)
xcrun notarytool submit VideoDownloader.dmg --keychain-profile "notarytool-password"

# Staple the notarization
xcrun stapler staple VideoDownloader.dmg
```

## 🍎 Native macOS UI (NEW!)

For a truly native macOS experience, try the **native Cocoa UI** version:

```bash
cd native-ui/
./run-native.sh
```

### ✨ Native UI Features
- **True macOS look** - Uses native Cocoa controls and styling
- **macOS integration** - Proper menu bar, window chrome, shortcuts (⌘Q, ⌘N)
- **WebKit preview** - Native web view for video thumbnails
- **Same download engine** - Reuses all existing yt-dlp logic
- **Better performance** - No GTK overhead

### 🚀 Quick Start (Native UI)
```bash
cd macos/native-ui/
./run-native.sh        # Simple development run
./build-native.sh      # Create full .app bundle
```

### UI Comparison

| Version | Look | Performance | Integration |
|---------|------|-------------|-------------|
| **GTK4/Libadwaita** | Linux-style | Good | Limited |
| **Native Cocoa** ⭐ | Native macOS | Excellent | Full |

See `native-ui/README.md` for detailed documentation.

## 🎯 Known Limitations

### Current Limitations
- **Theme Integration**: Limited native macOS theme support
- **System Integration**: No native macOS notifications/services
- **Performance**: May use more resources than native apps
- **Dependencies**: Requires Homebrew ecosystem

### Future Improvements
- Native macOS notifications
- Better theme integration
- Reduced dependency footprint
- Mac App Store compatibility

## 🤝 Contributing

### macOS-Specific Contributions
- Test on different macOS versions
- Improve DMG packaging
- Add code signing automation
- Native feature integration
- Performance optimizations

### Testing
- Test on Intel and Apple Silicon Macs
- Verify clean installation process
- Check dependency bundling
- Validate app bundle structure
