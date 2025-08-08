#!/bin/bash
# Video Downloader - macOS Build Script
# Single script to handle setup, building, and DMG creation

set -e

# Configuration
APP_NAME="Video Downloader"
APP_BUNDLE="VideoDownloader.app"
DMG_NAME="VideoDownloader"
VERSION="0.12.26"
IDENTIFIER="com.github.unrud.VideoDownloader"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log() { echo -e "${BLUE}ℹ️  $1${NC}"; }
success() { echo -e "${GREEN}✅ $1${NC}"; }
warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
error() { echo -e "${RED}❌ $1${NC}"; exit 1; }

# Usage
usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --setup-only      Only install dependencies and setup environment"
    echo "  --simple          Build simple executable (development)"
    echo "  --dmg             Build full DMG package (default)"
    echo "  --clean           Clean build directories before building"
    echo "  --help            Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0                # Build DMG package"
    echo "  $0 --simple       # Quick development build"
    echo "  $0 --setup-only   # Just setup environment"
    echo "  $0 --clean --dmg  # Clean build + DMG"
}

# Parse command line arguments
BUILD_TYPE="dmg"
CLEAN_BUILD=false
SETUP_ONLY=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --setup-only)
            SETUP_ONLY=true
            shift
            ;;
        --simple)
            BUILD_TYPE="simple"
            shift
            ;;
        --dmg)
            BUILD_TYPE="dmg"
            shift
            ;;
        --clean)
            CLEAN_BUILD=true
            shift
            ;;
        --help)
            usage
            exit 0
            ;;
        *)
            error "Unknown option: $1. Use --help for usage information."
            ;;
    esac
done

# Directories
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BUILD_DIR="$SCRIPT_DIR/build"

log "🍎 Video Downloader macOS Build Script"
log "Project root: $PROJECT_ROOT"
log "Build type: $BUILD_TYPE"

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    error "This script is for macOS only"
fi

# Function: Check and install Homebrew
setup_homebrew() {
    if ! command -v brew >/dev/null 2>&1; then
        log "📦 Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        
        # Add Homebrew to PATH for current session
        if [[ -f "/opt/homebrew/bin/brew" ]]; then
            eval "$(/opt/homebrew/bin/brew shellenv)"
        elif [[ -f "/usr/local/bin/brew" ]]; then
            eval "$(/usr/local/bin/brew shellenv)"
        fi
        success "Homebrew installed"
    else
        success "Homebrew already installed"
    fi
    
    log "🔄 Updating Homebrew..."
    brew update >/dev/null 2>&1
}

# Function: Install dependencies
install_dependencies() {
    log "🔧 Installing build dependencies..."
    
    local packages=(
        "python3" "git" "meson" "ninja" "pkg-config" "gettext"
        "gtk4" "libadwaita" "gobject-introspection" "pygobject3"
        "gtk+3" "ffmpeg" "yt-dlp" "librsvg"
    )
    
    for package in "${packages[@]}"; do
        if brew list "$package" &>/dev/null; then
            log "$package already installed"
        else
            log "Installing $package..."
            brew install "$package"
        fi
    done
    
    log "🐍 Installing Python dependencies..."
    pip3 install --user --upgrade pip >/dev/null 2>&1
    pip3 install --user pygobject pyxattr yt-dlp[default] mutagen pycryptodomex websockets brotli >/dev/null 2>&1
    
    success "All dependencies installed"
}

# Function: Setup environment
setup_environment() {
    log "🌍 Setting up environment..."
    
    # Set environment variables for current session
    export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
    export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
    export GTK_DATA_PREFIX="/opt/homebrew"
    export GTK_THEME=Adwaita
    export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
    export FONTCONFIG_PATH="/opt/homebrew/etc/fonts"
    export FONTCONFIG_FILE="/opt/homebrew/etc/fonts/fonts.conf"
    
    # Add Homebrew to PATH
    if [[ -f "/opt/homebrew/bin/brew" ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -f "/usr/local/bin/brew" ]]; then
        eval "$(/usr/local/bin/brew shellenv)"
    fi
    
    # Create environment file for future use
    local env_file="$HOME/.video-downloader-env"
    cat > "$env_file" << 'EOF'
# Video Downloader macOS Environment Setup
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME=Adwaita
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
export FONTCONFIG_PATH="/opt/homebrew/etc/fonts"
export FONTCONFIG_FILE="/opt/homebrew/etc/fonts/fonts.conf"

# Add Homebrew to PATH
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi
EOF
    
    success "Environment configured (saved to $env_file)"
}

# Function: Test installation
test_installation() {
    log "🧪 Testing installation..."
    
    # Test meson
    if ! command -v meson >/dev/null 2>&1; then
        error "meson not found"
    fi
    
    # Test Python imports
    python3 -c "
import sys
try:
    import gi
    gi.require_version('Gtk', '4.0')
    gi.require_version('Adw', '1')
    from gi.repository import Gtk, Adw
    print('✅ GTK4/Libadwaita imports successful', file=sys.stderr)
except Exception as e:
    print(f'❌ GTK4/Libadwaita import failed: {e}', file=sys.stderr)
    sys.exit(1)

try:
    import yt_dlp
    print('✅ yt-dlp import successful', file=sys.stderr)
except Exception as e:
    print(f'❌ yt-dlp import failed: {e}', file=sys.stderr)
    sys.exit(1)
"
    
    success "Installation test passed"
}

# Function: Build with meson
build_meson() {
    log "🔨 Building with meson..."
    
    cd "$PROJECT_ROOT"
    
    # Clean existing build
    if [[ -d "builddir" ]] && [[ "$CLEAN_BUILD" == true ]]; then
        rm -rf builddir
    fi
    
    # Create build directory if it doesn't exist
    if [[ ! -d "builddir" ]]; then
        meson setup builddir --prefix="$BUILD_DIR/install"
    fi
    
    meson compile -C builddir
    meson install -C builddir
    
    success "Meson build complete"
}

# Function: Build simple executable
build_simple() {
    log "📝 Creating simple launcher..."
    
    # Clean build directory
    if [[ "$CLEAN_BUILD" == true ]]; then
        rm -rf "$BUILD_DIR"
    fi
    mkdir -p "$BUILD_DIR"
    
    # Build with meson
    build_meson
    
    # Create launcher script
    cat > "$BUILD_DIR/video-downloader-macos" << 'EOF'
#!/bin/bash
# macOS Video Downloader Launcher
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Set up environment
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME="Adwaita"
export GSETTINGS_SCHEMA_DIR="$DIR/install/share/glib-2.0/schemas"
export XDG_DATA_DIRS="$DIR/install/share:/opt/homebrew/share:$XDG_DATA_DIRS"

# Change to a writable directory
cd "$HOME"

# Launch
exec "$DIR/install/bin/video-downloader" "$@"
EOF
    
    chmod +x "$BUILD_DIR/video-downloader-macos"
    
    success "Simple build complete: $BUILD_DIR/video-downloader-macos"
    
    # Test the build
    log "🧪 Testing build..."
    if "$BUILD_DIR/video-downloader-macos" --help >/dev/null 2>&1; then
        success "Build test passed!"
    else
        error "Build test failed!"
    fi
}

# Function: Build DMG
build_dmg() {
    log "📦 Creating DMG package..."
    
    # Clean build directory
    if [[ "$CLEAN_BUILD" == true ]]; then
        rm -rf "$BUILD_DIR"
    fi
    
    local app_dir="$BUILD_DIR/$APP_BUNDLE"
    local contents_dir="$app_dir/Contents"
    local macos_dir="$contents_dir/MacOS"
    local resources_dir="$contents_dir/Resources"
    local temp_dir="$BUILD_DIR/temp"
    local dmg_dir="$BUILD_DIR/dmg"
    
    mkdir -p "$macos_dir" "$resources_dir" "$temp_dir" "$dmg_dir"
    
    # Build with meson
    build_meson
    
    # Create launcher script
    cat > "$macos_dir/VideoDownloader" << 'EOF'
#!/bin/bash
# Get the directory of this script
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$(dirname "$DIR")"
RESOURCES_DIR="$APP_DIR/Resources"

# Set up environment
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME="Adwaita"
export GSETTINGS_SCHEMA_DIR="$RESOURCES_DIR/share/glib-2.0/schemas"
export XDG_DATA_DIRS="$RESOURCES_DIR/share:/opt/homebrew/share:$XDG_DATA_DIRS"
export PYTHONPATH="$RESOURCES_DIR/lib/python3.11/site-packages:$PYTHONPATH"

# Change to a writable directory
cd "$HOME"

# Launch the application
exec python3 "$RESOURCES_DIR/bin/video-downloader" "$@"
EOF
    
    chmod +x "$macos_dir/VideoDownloader"
    
    # Copy application files
    log "📋 Copying application files..."
    cp -r "$BUILD_DIR/install/"* "$resources_dir/"
    
    # Copy Python dependencies
    log "🐍 Installing Python dependencies in bundle..."
    pip3 install --target "$resources_dir/lib/python3.11/site-packages" \
        pygobject pyxattr yt-dlp[default] mutagen pycryptodomex websockets brotli >/dev/null 2>&1
    
    # Create Info.plist
    log "📄 Creating Info.plist..."
    cat > "$contents_dir/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>$APP_NAME</string>
    <key>CFBundleDisplayName</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$IDENTIFIER</string>
    <key>CFBundleVersion</key>
    <string>$VERSION</string>
    <key>CFBundleShortVersionString</key>
    <string>$VERSION</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleExecutable</key>
    <string>VideoDownloader</string>
    <key>CFBundleIconFile</key>
    <string>VideoDownloader</string>
    <key>LSMinimumSystemVersion</key>
    <string>11.0</string>
    <key>LSApplicationCategoryType</key>
    <string>public.app-category.utilities</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSRequiresAquaSystemAppearance</key>
    <false/>
</dict>
</plist>
EOF
    
    # Create app icon if possible
    log "🎨 Creating app icon..."
    if command -v rsvg-convert >/dev/null && command -v iconutil >/dev/null; then
        local svg_icon="$PROJECT_ROOT/data/com.github.unrud.VideoDownloader.svg"
        if [[ -f "$svg_icon" ]]; then
            local iconset_dir="$BUILD_DIR/VideoDownloader.iconset"
            mkdir -p "$iconset_dir"
            
            # Generate different icon sizes
            for size in 16 32 64 128 256 512 1024; do
                rsvg-convert -w $size -h $size "$svg_icon" > "$iconset_dir/icon_${size}x${size}.png" 2>/dev/null
                if [[ $size -le 512 ]]; then
                    rsvg-convert -w $((size*2)) -h $((size*2)) "$svg_icon" > "$iconset_dir/icon_${size}x${size}@2x.png" 2>/dev/null
                fi
            done
            
            # Create ICNS file
            iconutil -c icns "$iconset_dir" -o "$resources_dir/VideoDownloader.icns" 2>/dev/null
            rm -rf "$iconset_dir"
            success "App icon created"
        else
            warning "SVG icon not found, skipping icon creation"
        fi
    else
        warning "rsvg-convert or iconutil not found, skipping icon creation"
    fi
    
    # Prepare DMG contents
    log "📦 Preparing DMG contents..."
    cp -r "$app_dir" "$dmg_dir/"
    ln -s /Applications "$dmg_dir/Applications"
    
    # Create the DMG
    log "💿 Creating DMG..."
    local dmg_path="$BUILD_DIR/${DMG_NAME}-${VERSION}.dmg"
    
    hdiutil create -volname "$APP_NAME" \
        -srcfolder "$dmg_dir" \
        -ov -format UDZO \
        -imagekey zlib-level=9 \
        "$dmg_path" >/dev/null 2>&1
    
    success "DMG created: $dmg_path"
    success "Size: $(du -h "$dmg_path" | cut -f1)"
}

# Main execution
main() {
    # Setup phase
    setup_homebrew
    install_dependencies
    setup_environment
    test_installation
    
    if [[ "$SETUP_ONLY" == true ]]; then
        success "Setup complete! Environment saved to ~/.video-downloader-env"
        log "To use in future sessions: source ~/.video-downloader-env"
        exit 0
    fi
    
    # Build phase
    case "$BUILD_TYPE" in
        "simple")
            build_simple
            log "🚀 Run with: $BUILD_DIR/video-downloader-macos"
            ;;
        "dmg")
            build_dmg
            log "🎉 DMG ready for distribution!"
            ;;
    esac
    
    # Open build directory
    if command -v open >/dev/null; then
        open "$BUILD_DIR"
    fi
    
    success "Build complete!"
}

# Run main function
main "$@"
