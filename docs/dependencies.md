# Dependencies Documentation

## 📦 Dependency Overview

Video Downloader relies on a carefully curated set of dependencies to provide robust video downloading functionality while maintaining security and performance.

## 🔧 Core Runtime Dependencies

### System Dependencies

#### GTK4 and Libadwaita
- **GTK 4.0+**: Modern GUI toolkit with hardware acceleration
- **Libadwaita 1.0+**: GNOME design system implementation
- **Purpose**: Provides the native GNOME user interface
- **License**: LGPL 2.1+

```bash
# Ubuntu/Debian
sudo apt install libgtk-4-1 libadwaita-1-0 gir1.2-gtk-4.0 gir1.2-adw-1

# Fedora
sudo dnf install gtk4 libadwaita

# Arch Linux
sudo pacman -S gtk4 libadwaita
```

#### Python 3.10+
- **Version**: Python 3.10 or newer
- **Purpose**: Application runtime and scripting
- **License**: Python Software Foundation License

#### GObject Introspection
- **PyGObject**: Python bindings for GObject libraries
- **Purpose**: GTK4/Libadwaita integration with Python
- **License**: LGPL 2.1+

```python
# Required Python GI bindings
from gi.repository import Gtk, Adw, Gio, GLib, GdkPixbuf
```

### Core Python Dependencies

#### yt-dlp
- **Version**: 2025.7.21 (current)
- **Purpose**: Core video extraction and download engine
- **License**: The Unlicense (Public Domain)
- **Repository**: https://github.com/yt-dlp/yt-dlp

```python
# Usage in application
import yt_dlp
from yt_dlp.postprocessor.common import PostProcessor
from yt_dlp.postprocessor.ffmpeg import FFmpegPostProcessor
```

**Key Features Used**:
- Video/audio extraction from 1000+ sites
- Format selection and quality filtering
- Playlist support and metadata extraction
- Post-processing pipeline integration

#### pyxattr
- **Version**: 0.8.1
- **Purpose**: Extended file attributes support
- **License**: LGPL 2.1+
- **Repository**: https://github.com/iustin/pyxattr

```python
# Used by yt-dlp for metadata storage
import xattr
```

### Media Processing Dependencies

#### FFmpeg
- **Version**: 7.1.1+ (bundled in packages)
- **Purpose**: Video/audio processing and conversion
- **License**: LGPL 2.1+ / GPL 2+ (depending on build)

**Components Used**:
- **Video Conversion**: Format transcoding and quality adjustment
- **Audio Extraction**: MP3 conversion with metadata
- **Subtitle Processing**: Format conversion (VTT, SRT)
- **Thumbnail Generation**: Image extraction and resizing

**FFmpeg Configuration**:
```bash
# Snap build configuration
--enable-gpl --enable-shared --enable-gnutls
--enable-libmp3lame --enable-libvorbis
--disable-static --disable-debug --disable-doc
```

#### Mutagen
- **Version**: 1.47.0
- **Purpose**: Audio metadata reading and writing
- **License**: GPL 2+
- **Repository**: https://github.com/quodlibet/mutagen

```python
# Metadata handling for audio files
from mutagen.mp3 import MP3
from mutagen.id3 import ID3
```

### Network and Cryptography

#### pycryptodomex
- **Version**: 3.23.0
- **Purpose**: Cryptographic functions for encrypted content
- **License**: BSD 2-Clause
- **Repository**: https://github.com/Legrandin/pycryptodome

**Usage**:
- Stream decryption for protected content
- Hash verification for downloaded files
- Certificate validation

#### websockets
- **Version**: 15.0.1
- **Purpose**: WebSocket support for live streams
- **License**: BSD 3-Clause
- **Repository**: https://github.com/aaugustin/websockets

#### brotli
- **Version**: 1.1.0
- **Purpose**: Compression support for HTTP responses
- **License**: MIT
- **Repository**: https://github.com/google/brotli

```python
# Used automatically by yt-dlp for compressed content
import brotli
```

## 🛠️ Build Dependencies

### Build System

#### Meson
- **Version**: 0.62.0+
- **Purpose**: Build system and configuration
- **License**: Apache 2.0

```meson
# Project configuration
project('video-downloader',
  version: '0.12.26',
  meson_version: '>= 0.62.0'
)
```

#### Ninja
- **Purpose**: Build executor (backend for Meson)
- **License**: Apache 2.0

### Development Tools

#### gettext
- **Purpose**: Internationalization and localization
- **License**: GPL 3+

```bash
# Translation workflow
xgettext --files-from=po/POTFILES --output=po/video-downloader.pot
msgmerge --update po/de.po po/video-downloader.pot
```

#### AppStream
- **Purpose**: Metadata validation for software centers
- **License**: LGPL 2.1+

#### librsvg2-bin
- **Purpose**: SVG icon processing during build
- **License**: LGPL 2+

## 📋 Version Management

### Dependency Pinning Strategy

#### Production Dependencies
```python
# Exact versions for reproducible builds
yt-dlp==2025.7.21
pyxattr==0.8.1
mutagen==1.47.0
pycryptodomex==3.23.0
websockets==15.0.1
brotli==1.1.0
```

#### Flexible System Dependencies
```xml
<!-- Minimum versions for distribution compatibility -->
<requires lib="gtk" version="4.0"/>
<requires lib="libadwaita" version="1.0"/>
```

### Update Policy

#### Security Updates
- **Critical**: Immediate updates for security vulnerabilities
- **yt-dlp**: Monthly updates for site compatibility
- **System libs**: Follow distribution security updates

#### Feature Updates
- **Major versions**: Careful evaluation and testing
- **Minor versions**: Regular updates with testing
- **Patch versions**: Automated where safe

## 🏗️ Platform-Specific Dependencies

### Flatpak Dependencies

#### Runtime Platform
```json
{
    "runtime": "org.gnome.Platform",
    "runtime-version": "47",
    "sdk": "org.gnome.Sdk"
}
```

#### Extension Dependencies
```json
"add-extensions": {
    "org.freedesktop.Platform.ffmpeg-full": {
        "directory": "lib/ffmpeg",
        "version": "24.08"
    }
}
```

#### Bundled Dependencies
- All Python packages bundled in Flatpak
- FFmpeg extension separately maintained
- Isolated from system dependencies

### Snap Dependencies

#### Base System
```yaml
base: core22  # Ubuntu 22.04 LTS base
confinement: strict
```

#### Custom Builds
```yaml
# FFmpeg built from source for compatibility
parts:
  ffmpeg:
    plugin: autotools
    source: https://ffmpeg.org/releases/ffmpeg-7.1.1.tar.xz
```

#### Stage Packages
```yaml
stage-packages:
  - libmp3lame0  # MP3 encoding support
  - xdg-user-dirs  # User directory detection
```

### Native Package Dependencies

#### Debian/Ubuntu
```bash
# Runtime dependencies
python3-gi python3-gi-cairo gir1.2-gtk-4.0 gir1.2-adw-1
python3-yt-dlp python3-xattr python3-mutagen
ffmpeg

# Build dependencies  
python3-dev meson ninja-build gettext appstream librsvg2-bin
```

#### Fedora
```bash
# Runtime dependencies
python3-gobject gtk4 libadwaita
python3-yt-dlp python3-pyxattr python3-mutagen
ffmpeg

# Build dependencies
python3-devel meson ninja-build gettext appstream librsvg2-tools
```

#### Arch Linux
```bash
# Runtime dependencies
python-gobject gtk4 libadwaita
python-yt-dlp python-pyxattr python-mutagen
ffmpeg

# Build dependencies
python base-devel meson ninja gettext appstream librsvg
```

#### macOS (Homebrew)
```bash
# Runtime dependencies
python3 pygobject3 gtk4 libadwaita
yt-dlp ffmpeg

# Build dependencies  
meson ninja pkg-config gettext
gobject-introspection

# Python packages
pip3 install --user pyxattr mutagen pycryptodomex websockets brotli
```

#### macOS (MacPorts)
```bash
# Runtime dependencies
python310 py310-gobject3 gtk4 +universal libadwaita +universal
yt-dlp ffmpeg

# Build dependencies
meson ninja pkgconfig gettext
gobject-introspection +universal

# Python packages
pip3 install --user pyxattr mutagen pycryptodomex websockets brotli
```

## 🔍 Dependency Analysis

### License Compatibility

#### License Matrix
| Component | License | Compatible |
|-----------|---------|------------|
| yt-dlp | Unlicense | ✅ Public Domain |
| FFmpeg | LGPL/GPL | ✅ Compatible |
| GTK4 | LGPL 2.1+ | ✅ Compatible |
| Libadwaita | LGPL 2.1+ | ✅ Compatible |
| pyxattr | LGPL 2.1+ | ✅ Compatible |
| mutagen | GPL 2+ | ✅ Compatible |
| pycryptodomex | BSD 2-Clause | ✅ Compatible |
| websockets | BSD 3-Clause | ✅ Compatible |
| brotli | MIT | ✅ Compatible |

#### Overall License
- **Video Downloader**: GPL 3+ (most restrictive dependency)
- **Compatible**: All dependencies compatible with GPL 3+
- **Distribution**: Can be distributed under GPL 3+

### Security Considerations

#### Trusted Sources
- **Python packages**: PyPI with signature verification
- **System packages**: Distribution repositories
- **FFmpeg**: Official releases with checksums

#### Sandboxing Impact
- **Flatpak**: All dependencies sandboxed
- **Snap**: Strict confinement with limited access
- **Native**: Standard system security model

### Performance Impact

#### Resource Usage
- **Memory**: ~50-100MB baseline + download buffers
- **CPU**: Varies with video processing complexity
- **Disk**: Temporary files during processing
- **Network**: Download bandwidth + metadata requests

#### Optimization Strategies
- **Lazy Loading**: Load heavy dependencies on demand
- **Process Isolation**: Separate download process
- **Cleanup**: Automatic temporary file removal
- **Caching**: Metadata and thumbnail caching

### Platform-Specific Considerations

#### Linux (Primary Platform)
- **Native Integration**: Full GNOME/GTK ecosystem support
- **Package Management**: System package managers handle dependencies
- **Performance**: Optimal performance and resource usage
- **Stability**: Most tested and stable platform

#### macOS (Experimental Support)
- **Installation Complexity**: Requires Homebrew or MacPorts setup
- **Theme Limitations**: Limited native theme integration
- **Performance**: May have higher resource usage due to compatibility layers
- **Known Issues**:
  - Font rendering may differ from native macOS apps
  - Some GTK widgets may not follow macOS conventions
  - Requires manual environment variable setup

##### macOS Environment Setup
```bash
# Create a startup script for consistent environment
cat > ~/bin/video-downloader-macos.sh << 'EOF'
#!/bin/bash
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_THEME=Adwaita
export GTK_DATA_PREFIX="/opt/homebrew"
export PYTHONPATH="$PWD/src:$PYTHONPATH"

cd /path/to/video-downloader
python3 -m video_downloader.main "$@"
EOF

chmod +x ~/bin/video-downloader-macos.sh
```

##### macOS Limitations
- **No Sandboxing**: No Flatpak/Snap equivalent sandboxing
- **Manual Updates**: Dependencies must be updated manually
- **Integration**: Limited system integration compared to Linux
- **Testing**: Less extensively tested than Linux platforms

## 🔄 Dependency Monitoring

### Automated Updates

#### x-checker Integration
```json
// Automatic dependency tracking in Flatpak
"x-checker-data": {
    "type": "pypi",
    "name": "yt-dlp",
    "packagetype": "bdist_wheel"
}
```

#### Security Scanning
- **Dependabot**: GitHub security alerts
- **SPDX**: Software bill of materials
- **CVE Monitoring**: Known vulnerability tracking

### Manual Review Process

#### Update Evaluation
1. **Security Impact**: Vulnerability assessment
2. **API Compatibility**: Breaking change analysis  
3. **Performance Impact**: Benchmark comparison
4. **Testing Coverage**: Validation test suite
5. **User Impact**: Feature and behavior changes

This dependency management ensures Video Downloader maintains security, stability, and compatibility across different deployment scenarios while leveraging best-in-class components for video downloading functionality.
