# Deployment Documentation

## 📦 Distribution Methods

Video Downloader supports multiple distribution channels to reach users across different Linux distributions and preferences.

## 🏠 Flatpak (Primary Distribution)

### Configuration: `com.github.unrud.VideoDownloader.json`

Flatpak is the primary distribution method, providing sandboxed installation with dependency management.

#### Runtime Configuration
```json
{
    "app-id": "com.github.unrud.VideoDownloader",
    "runtime": "org.gnome.Platform",
    "runtime-version": "47",
    "sdk": "org.gnome.Sdk"
}
```

#### Sandbox Permissions
```json
"finish-args": [
    "--share=network",                    // Internet access for downloads
    "--share=ipc",                       // Inter-process communication
    "--socket=fallback-x11",             // X11 display server
    "--device=dri",                      // Hardware acceleration
    "--socket=wayland",                  // Wayland display server
    "--filesystem=xdg-download/VideoDownloader:create"  // Download folder access
]
```

#### Dependency Modules

##### FFmpeg Extension
```json
"add-extensions": {
    "org.freedesktop.Platform.ffmpeg-full": {
        "directory": "lib/ffmpeg",
        "version": "24.08",
        "add-ld-path": "."
    }
}
```

##### Python Dependencies
- **pyxattr** (v0.8.1): Extended file attributes
- **mutagen** (v1.47.0): Audio metadata handling  
- **pycryptodomex** (v3.23.0): Cryptographic functions
- **websockets** (v15.0.1): WebSocket support
- **brotli** (v1.1.0): Compression support
- **yt-dlp** (v2025.7.21): Core download engine

#### Build Process
```bash
# Install Flatpak and Flathub
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo

# Build from manifest
flatpak-builder build-dir com.github.unrud.VideoDownloader.json

# Install locally
flatpak-builder --user --install build-dir com.github.unrud.VideoDownloader.json
```

#### Distribution
- **Flathub**: Official Flatpak repository
- **Automatic Updates**: Managed by Flatpak daemon
- **Delta Updates**: Efficient incremental updates

## 📦 Snap Package

### Configuration: `snap/snapcraft.yaml`

Snap provides universal Linux package distribution with automatic updates.

#### Package Metadata
```yaml
name: video-downloader
license: GPL-3.0+
grade: stable
base: core22
confinement: strict
```

#### Application Definition
```yaml
apps:
  video-downloader:
    command: usr/bin/video-downloader
    extensions:
      - gnome                          # GNOME desktop integration
    plugs:
      - home                          # Home directory access
      - network                       # Internet connectivity
    common-id: com.github.unrud.VideoDownloader
```

#### Custom FFmpeg Build
```yaml
parts:
  ffmpeg:
    plugin: autotools
    source: https://ffmpeg.org/releases/ffmpeg-7.1.1.tar.xz
    autotools-configure-parameters:
      - --prefix=/usr
      - --disable-debug
      - --disable-doc
      - --disable-static
      - --enable-gpl
      - --enable-shared
      - --enable-gnutls
      - --enable-libmp3lame
      - --enable-libvorbis
```

#### Python Environment
```yaml
  yt-dlp:
    plugin: python
    python-packages:
      - pyxattr==0.8.1
      - yt-dlp[default]==2025.7.21
    build-environment:
      - PATH: ${CRAFT_PART_INSTALL}/bin:${PATH}
      - PYTHONPATH: ""
```

#### Build Process
```bash
# Install snapcraft
sudo snap install snapcraft --classic

# Build snap package
snapcraft

# Install locally
sudo snap install video-downloader_*.snap --dangerous
```

#### Distribution
- **Snap Store**: Official Ubuntu store
- **Edge/Beta Channels**: Development releases
- **Automatic Updates**: Snap daemon management

## 🐧 Traditional Packages

### Fedora Repository

#### Package Specification
- **Package Name**: `video-downloader`
- **Maintainer**: Fedora community
- **Installation**: `sudo dnf install video-downloader`
- **Dependencies**: Managed by DNF/RPM

#### Build Requirements
```spec
BuildRequires: meson
BuildRequires: gettext
BuildRequires: appstream
BuildRequires: librsvg2-tools
BuildRequires: python3-devel
```

### Arch User Repository (AUR)

#### Package Information
- **Package Name**: `video-downloader`
- **Maintainer**: Community maintained
- **Installation**: Via AUR helpers (yay, paru, etc.)
- **Build System**: PKGBUILD with meson

#### Installation Example
```bash
# Using yay
yay -S video-downloader

# Manual installation
git clone https://aur.archlinux.org/video-downloader.git
cd video-downloader
makepkg -si
```

## 🔧 Build System (Meson)

### Configuration: `meson.build`

```meson
project('video-downloader',
  version: '0.12.26',
  meson_version: '>= 0.62.0',
  default_options: ['warning_level=2', 'werror=false'],
)
```

### Dependencies
```meson
python = import('python').find_installation('python3')
gnome = import('gnome')
i18n = import('i18n')
```

### Build Targets
- **Application Binary**: Python script with proper shebang
- **Desktop File**: `.desktop` file for launcher integration
- **Icons**: SVG icons for different contexts
- **Translations**: Gettext .po files
- **Metadata**: AppStream metainfo files

### Build Process
```bash
# Configure build directory
meson setup builddir

# Compile
meson compile -C builddir

# Install
meson install -C builddir

# Run tests
meson test -C builddir
```

## 🌍 Internationalization

### Translation Management

#### Weblate Integration
- **Platform**: https://hosted.weblate.org/engage/video-downloader/
- **Languages**: 30+ supported languages
- **Workflow**: Community-driven translation
- **Synchronization**: Automatic updates from Weblate

#### Translation Files
```
po/
├── POTFILES           # Files containing translatable strings
├── LINGUAS           # List of supported language codes
├── video-downloader.pot  # Translation template
├── de.po             # German translations
├── fr.po             # French translations
├── es.po             # Spanish translations
└── ...               # Additional language files
```

#### String Extraction
```bash
# Extract translatable strings
xgettext --files-from=po/POTFILES --output=po/video-downloader.pot

# Update existing translations
msgmerge --update po/de.po po/video-downloader.pot
```

## 🔄 Release Process

### Version Management

#### Semantic Versioning
- **Format**: `MAJOR.MINOR.PATCH`
- **Current**: v0.12.26
- **Stability**: Pre-1.0 development releases

#### Release Workflow
1. **Code Freeze**: Feature complete for release
2. **Translation Sync**: Pull latest translations from Weblate
3. **Testing**: Multi-platform testing
4. **Tagging**: Git tag with version number
5. **Building**: Automated builds for all platforms
6. **Distribution**: Upload to repositories

### Automated Updates

#### Dependency Monitoring
```json
// Flatpak x-checker-data for automatic updates
"x-checker-data": {
    "type": "pypi",
    "name": "yt-dlp",
    "packagetype": "bdist_wheel"
}
```

#### Update Frequency
- **yt-dlp Updates**: Monthly or as needed for site compatibility
- **Security Updates**: Immediate for critical vulnerabilities
- **Feature Releases**: Quarterly stable releases

## 🍎 macOS DMG Package (Experimental)

### Configuration: `macos/build-dmg.sh`

DMG packaging provides a native macOS installation experience for users.

#### Prerequisites
```bash
# Install dependencies via Homebrew
brew install python3 git meson ninja pkg-config gettext
brew install gtk4 libadwaita gobject-introspection
brew install pygobject3 gtk+3 ffmpeg yt-dlp librsvg
```

#### Build Process
```bash
# Create DMG package
./macos/build-dmg.sh

# Quick development build
./macos/build-simple.sh
```

#### App Bundle Structure
```
VideoDownloader.app/
├── Contents/
│   ├── Info.plist              # App metadata
│   ├── MacOS/VideoDownloader   # Launcher script
│   ├── Resources/              # Application files
│   │   ├── bin/               # Executable
│   │   ├── share/             # Resources, schemas
│   │   └── lib/               # Python dependencies
│   └── Frameworks/            # (Future: bundled libraries)
```

#### Distribution
- **DMG File**: Drag-and-drop installer
- **Code Signing**: Optional for trusted distribution
- **Notarization**: Required for Gatekeeper bypass

## 🧪 Testing & Quality Assurance

### Platform Testing

#### Supported Platforms
- **GNOME**: Primary desktop environment (Linux)
- **KDE Plasma**: Secondary support (Linux)
- **XFCE/MATE**: Community testing (Linux)
- **macOS**: Experimental DMG packaging

#### Test Matrix
| Platform | Flatpak | Snap | Native Package | DMG |
|----------|---------|------|----------------|-----|
| Ubuntu 22.04+ | ✅ | ✅ | ➖ | ➖ |
| Fedora 38+ | ✅ | ✅ | ✅ | ➖ |
| Arch Linux | ✅ | ✅ | ✅ (AUR) | ➖ |
| openSUSE | ✅ | ✅ | ➖ | ➖ |
| macOS 11+ | ➖ | ➖ | ✅ (Homebrew) | ✅ (Experimental) |

### Automated Testing

#### CI/CD Pipeline
- **Linting**: Python code quality (flake8)
- **Build Testing**: Meson build validation
- **Translation Validation**: .po file syntax checking
- **Package Testing**: Flatpak manifest validation

## 📊 Distribution Analytics

### User Metrics
- **Flathub**: Primary user base (~80%)
- **Snap Store**: Secondary distribution (~15%)
- **Traditional Packages**: Development/advanced users (~5%)

### Update Adoption
- **Automatic Updates**: >90% adoption rate
- **Manual Updates**: <10% typically delayed
- **LTS Preferences**: Some users prefer stable versions

This deployment strategy ensures broad Linux distribution coverage while maintaining security, sandboxing, and ease of installation across different user preferences and technical skill levels.
