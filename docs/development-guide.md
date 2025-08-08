# Development Guide

## 🚀 Getting Started

This guide will help you set up a development environment for Video Downloader and contribute to the project.

## 📋 Prerequisites

### System Requirements

#### Linux Development Environment (Primary)
- **OS**: Linux distribution (Ubuntu 22.04+, Fedora 38+, Arch Linux)
- **Desktop**: GNOME 42+ recommended (for native testing)
- **Python**: Python 3.10 or newer
- **Git**: Version control system

#### macOS Development Environment (Experimental)
- **OS**: macOS 11+ (Big Sur or newer)
- **Package Manager**: Homebrew or MacPorts
- **Python**: Python 3.10 or newer
- **Xcode**: Command Line Tools

#### Required Development Tools

##### Linux Distributions
```bash
# Ubuntu/Debian
sudo apt install build-essential git python3-dev python3-pip meson ninja-build
sudo apt install gettext appstream librsvg2-bin
sudo apt install python3-gi python3-gi-cairo gir1.2-gtk-4.0 gir1.2-adw-1

# Fedora
sudo dnf install gcc git python3-devel python3-pip meson ninja-build
sudo dnf install gettext appstream librsvg2-tools
sudo dnf install python3-gobject gtk4-devel libadwaita-devel

# Arch Linux
sudo pacman -S base-devel git python python-pip meson ninja
sudo pacman -S gettext appstream librsvg
sudo pacman -S python-gobject gtk4 libadwaita
```

##### macOS (via Homebrew)
```bash
# Install Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install core dependencies
brew install python3 git meson ninja pkg-config gettext
brew install gtk4 libadwaita gobject-introspection
brew install pygobject3 gtk+3 
brew install ffmpeg yt-dlp

# Install Python dependencies
pip3 install --user pygobject pyxattr yt-dlp[default]
```

##### macOS (via MacPorts)
```bash
# Install MacPorts dependencies
sudo port install python310 git meson ninja pkgconfig gettext
sudo port install gtk4 libadwaita +universal
sudo port install py310-gobject3 +universal
sudo port install ffmpeg yt-dlp

# Install Python dependencies
pip3 install --user pygobject pyxattr yt-dlp[default]
```

### Development Dependencies

#### Python Dependencies
```bash
# Core runtime dependencies
pip3 install --user pygobject pyxattr yt-dlp[default]

# Development tools
pip3 install --user flake8 black mypy
```

#### Optional Tools
```bash
# Flatpak development
flatpak install flathub org.gnome.Sdk//47 org.gnome.Platform//47
flatpak install flathub org.flatpak.Builder

# Container development
sudo apt install podman  # or docker
```

## 🛠️ Development Setup

### 1. Clone the Repository

```bash
# Clone the main repository
git clone https://github.com/Unrud/video-downloader.git
cd video-downloader

# Set up remote for contributions
git remote add fork https://github.com/YOUR_USERNAME/video-downloader.git
```

### 2. Configure Build Environment

```bash
# Create build directory
meson setup builddir

# Configure development options
meson configure builddir -Dprefix=/usr/local
```

### 3. Build the Application

```bash
# Build the application
meson compile -C builddir

# Install to local prefix (optional)
meson install -C builddir
```

### 4. Development Workflow

#### Running from Source

##### Linux
```bash
# Set up Python path
export PYTHONPATH=$PWD/src:$PYTHONPATH

# Run the application
python3 -m video_downloader.main

# Or run with debug logging
G_MESSAGES_DEBUG=all python3 -m video_downloader.main
```

##### macOS
```bash
# Set up Python path and environment
export PYTHONPATH=$PWD/src:$PYTHONPATH

# Set up GTK/GI environment (Homebrew)
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"

# Run the application
python3 -m video_downloader.main

# For debugging (macOS uses different logging)
G_MESSAGES_DEBUG=all python3 -m video_downloader.main
```

#### Testing Changes
```bash
# Run linting
meson test -C builddir

# Manual testing with specific URL
python3 -m video_downloader.main --url "https://example.com/video"
```

## 🧪 Testing

### Automated Testing

#### Code Quality
```bash
# Python linting (if flake8 is available)
meson test -C builddir

# Manual linting
flake8 src/ --max-line-length=88 --extend-ignore=E203,W503
```

#### Translation Testing
```bash
# Check translation files
msgfmt --check po/de.po
msgfmt --check po/fr.po

# Test string extraction
ninja -C builddir video-downloader-pot
```

### Manual Testing

#### Test Scenarios
1. **Single Video Download**
   - Test various video platforms
   - Different quality settings
   - Audio vs video modes

2. **Playlist Downloads**
   - YouTube playlists
   - User confirmation dialogs
   - Progress reporting

3. **Authentication**
   - Private/unlisted videos
   - Password-protected content
   - Login flows

4. **Error Handling**
   - Invalid URLs
   - Network errors
   - Insufficient permissions

#### Test URLs
```python
# Safe test URLs for development
TEST_URLS = [
    "https://archive.org/details/BigBuckBunny_124",  # Public domain video
    "https://www.youtube.com/watch?v=jNQXAC9IVRw",   # Creative Commons
    "https://vimeo.com/148751763",                   # Vimeo test video
]
```

### UI Testing

#### Visual Testing
```bash
# Test with different themes
GTK_THEME=Adwaita:dark python3 -m video_downloader.main
GTK_THEME=Adwaita:light python3 -m video_downloader.main

# Test with scaling
GDK_SCALE=2 python3 -m video_downloader.main
```

#### Accessibility Testing
```bash
# Screen reader testing
export GSETTINGS_SCHEMA_DIR=$PWD/builddir/data
gsettings set org.gnome.desktop.a11y.applications screen-reader-enabled true
```

## 🐛 Debugging

### Debug Output

#### Application Debugging
```bash
# Enable all debug output
G_MESSAGES_DEBUG=all python3 -m video_downloader.main

# Enable specific debug categories
G_MESSAGES_DEBUG=yt-dlp,gobject-ref python3 -m video_downloader.main

# Python debugging
python3 -X dev -m video_downloader.main
```

#### yt-dlp Integration
```bash
# Debug yt-dlp subprocess
G_MESSAGES_DEBUG=yt-dlp python3 -m video_downloader.main

# Direct yt-dlp testing
python3 -m video_downloader.downloader.__main__
```

### Common Issues

#### Import Errors
```bash
# Missing GTK bindings
pip3 install --user pygobject

# Missing libadwaita
sudo apt install gir1.2-adw-1  # Ubuntu
sudo dnf install libadwaita-devel  # Fedora
```

#### Runtime Errors
```bash
# Schema not found
export GSETTINGS_SCHEMA_DIR=$PWD/builddir/data

# Missing icons
export XDG_DATA_DIRS=$PWD/builddir/data:$XDG_DATA_DIRS
```

#### macOS-Specific Issues

##### PyGObject Import Errors
```bash
# Install pygobject with proper flags
pip3 install --user --no-cache-dir pygobject

# Set up environment for Homebrew
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0"

# For Apple Silicon Macs
arch -arm64 pip3 install --user pygobject
```

##### GTK Theme Issues
```bash
# Force GTK theme (macOS doesn't have native themes)
export GTK_THEME=Adwaita

# Set up icon theme path
export GTK_DATA_PREFIX="/opt/homebrew"
```

##### Missing libadwaita
```bash
# Ensure libadwaita is properly installed
brew reinstall libadwaita
brew link --overwrite libadwaita

# Verify installation
pkg-config --modversion libadwaita-1
```

##### Font Rendering Issues
```bash
# Set up font configuration
export FONTCONFIG_PATH="/opt/homebrew/etc/fonts"
export FONTCONFIG_FILE="/opt/homebrew/etc/fonts/fonts.conf"
```

## 🔄 Development Workflow

### Branch Management

#### Git Workflow
```bash
# Create feature branch
git checkout -b feature/new-feature

# Make changes and commit
git add .
git commit -m "Add new feature: description"

# Push to fork
git push fork feature/new-feature
```

#### Commit Guidelines
```
Format: type(scope): description

Types:
- feat: New feature
- fix: Bug fix
- docs: Documentation changes
- style: Code style changes
- refactor: Code refactoring
- test: Testing changes
- chore: Build/tool changes

Examples:
feat(ui): add dark mode toggle
fix(downloader): handle network timeouts
docs(api): update component documentation
```

### Code Style

#### Python Style Guide
```python
# Use Black formatting
black src/ --line-length=88

# Follow PEP 8 conventions
# Use type hints where appropriate
def download_video(url: str, quality: int = 720) -> bool:
    """Download video with specified quality."""
    pass

# Use descriptive variable names
download_progress = 0.75
video_metadata = extract_metadata(video_file)
```

#### GTK/GObject Conventions
```python
# Use GObject properties for data binding
class Model(GObject.GObject):
    download_progress = GObject.Property(type=float, default=0.0)

# Use snake_case for Python, but respect GTK naming
self.main_stack_wdg.set_visible_child_name('download')
```

### Internationalization

#### Adding Translatable Strings
```python
# Import gettext
import gettext
N_ = gettext.gettext

# Mark strings for translation
message = N_('Download completed successfully')
dialog_title = N_('Invalid folder selected')
```

#### Updating Translations
```bash
# Extract new strings
ninja -C builddir video-downloader-pot

# Update existing translations
msgmerge --update po/de.po po/video-downloader.pot

# Test translations
LANGUAGE=de_DE python3 -m video_downloader.main
```

## 📦 Packaging Development

### Flatpak Development

#### Local Development Build
```bash
# Build Flatpak from source
flatpak-builder --user --install build-flatpak com.github.unrud.VideoDownloader.json

# Run Flatpak version
flatpak run com.github.unrud.VideoDownloader

# Debug Flatpak
flatpak run --devel --talk-name=org.freedesktop.DBus com.github.unrud.VideoDownloader
```

#### Manifest Updates
```json
// Update dependency versions in manifest
{
    "name": "yt-dlp",
    "sources": [{
        "type": "file",
        "url": "https://files.pythonhosted.org/packages/.../yt_dlp-VERSION.whl",
        "sha256": "NEW_HASH"
    }]
}
```

### Snap Development

#### Local Snap Build
```bash
# Build snap package
snapcraft

# Install development snap
sudo snap install --dangerous video-downloader_*.snap

# Debug snap
snap run --shell video-downloader
```

## 🤝 Contributing

### Pull Request Process

1. **Fork and Clone**
   ```bash
   # Fork on GitHub, then clone
   git clone https://github.com/YOUR_USERNAME/video-downloader.git
   ```

2. **Create Feature Branch**
   ```bash
   git checkout -b feature/description
   ```

3. **Make Changes**
   - Follow coding standards
   - Add tests if applicable
   - Update documentation

4. **Test Changes**
   ```bash
   # Run all tests
   meson test -C builddir
   
   # Test manually
   python3 -m video_downloader.main
   ```

5. **Submit Pull Request**
   - Clear description of changes
   - Reference related issues
   - Include testing steps

### Issue Reporting

#### Bug Reports
Include:
- Operating system and version
- Installation method (Flatpak, Snap, etc.)
- Video URL (if applicable and public)
- Error messages and logs
- Steps to reproduce

#### Feature Requests
Include:
- Use case description
- Proposed implementation approach
- Potential alternatives considered
- Impact on existing functionality

## 🔧 Advanced Development

### Custom Post-Processors

#### Creating New Post-Processors
```python
from yt_dlp.postprocessor.common import PostProcessor

class CustomPostProcessor(PostProcessor):
    def run(self, info):
        # Custom processing logic
        files_to_delete = []
        # ... processing code ...
        return files_to_delete, info
```

### RPC Protocol Extension

#### Adding New RPC Methods
```python
# In HandlerInterface
def on_new_event(self, data: str) -> Response[None]:
    raise NotImplementedError

# In implementation
def on_new_event(self, data):
    # Handle new event
    pass
```

### Performance Profiling

#### Profiling Tools
```bash
# Python profiling
python3 -m cProfile -o profile.stats -m video_downloader.main

# Memory profiling
python3 -X tracemalloc -m video_downloader.main

# GTK Inspector
GTK_DEBUG=interactive python3 -m video_downloader.main
```

This development guide provides a comprehensive foundation for contributing to Video Downloader, from basic setup to advanced development techniques.
