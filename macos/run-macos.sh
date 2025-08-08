#!/bin/bash
# Quick script to run Video Downloader on macOS
# No DMG creation, just get it working!

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log() { echo -e "${GREEN}→ $1${NC}"; }
warn() { echo -e "${YELLOW}⚠ $1${NC}"; }
error() { echo -e "${RED}✗ $1${NC}"; exit 1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

log "🍎 Quick macOS setup for Video Downloader"

# Check if we're on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    error "This script is for macOS only"
fi

# Check if Homebrew exists
if ! command -v brew >/dev/null 2>&1; then
    error "Homebrew required. Install with: /bin/bash -c \"\$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)\""
fi

# Add Homebrew to PATH
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Check critical dependencies (install only if missing)
log "🔍 Checking dependencies..."

# Check Python
if ! command -v python3 >/dev/null 2>&1; then
    log "Installing python3..."
    brew install python3
fi

# Check and install GTK4 and related packages
log "📦 Installing GTK4 and Libadwaita..."
# Install all required packages at once
brew install gtk4 libadwaita gobject-introspection pygobject3 ffmpeg yt-dlp meson ninja \
             desktop-file-utils gettext pkg-config glib

# Check/Install uv
if ! command -v uv >/dev/null 2>&1; then
    log "Installing uv (Python package manager)..."
    brew install uv
fi

# Create/activate virtual environment with uv
log "🐍 Setting up Python virtual environment..."
VENV_DIR="$PROJECT_ROOT/.venv"

if [[ ! -d "$VENV_DIR" ]]; then
    log "Creating virtual environment with uv..."
    cd "$PROJECT_ROOT"
    uv venv --python python3
fi

# Activate virtual environment
source "$VENV_DIR/bin/activate"

# Set up environment BEFORE installing Python packages
log "🌍 Setting up environment..."
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME="Adwaita"
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
export PYTHONPATH="$PROJECT_ROOT/src:$PYTHONPATH"

# Install Python packages in virtual environment with proper environment
log "📦 Installing Python packages..."
PKG_CONFIG_PATH="$PKG_CONFIG_PATH" \
GI_TYPELIB_PATH="$GI_TYPELIB_PATH" \
uv pip install pygobject pyxattr yt-dlp[default] mutagen pycryptodomex websockets brotli

# Test imports with detailed debugging
log "🧪 Testing imports..."
python -c "
import os
print(f'PKG_CONFIG_PATH: {os.environ.get(\"PKG_CONFIG_PATH\", \"NOT_SET\")}')
print(f'GI_TYPELIB_PATH: {os.environ.get(\"GI_TYPELIB_PATH\", \"NOT_SET\")}')

try:
    import gi
    print('✅ gi import successful')
    
    # Check available repositories
    print('Available GI repositories:')
    import os
    typelib_paths = os.environ.get('GI_TYPELIB_PATH', '').split(':')
    for path in typelib_paths:
        if path and os.path.exists(path):
            typelibs = [f for f in os.listdir(path) if f.endswith('.typelib')]
            print(f'  {path}: {len(typelibs)} typelibs')
            for t in sorted(typelibs)[:5]:  # Show first 5
                print(f'    - {t}')
    
    gi.require_version('Gtk', '4.0')
    print('✅ Gtk 4.0 requirement successful')
    
    gi.require_version('Adw', '1')
    print('✅ Adw 1 requirement successful')
    
    from gi.repository import Gtk, Adw
    print('✅ Gtk and Adw imports successful')
    
    import yt_dlp
    print('✅ yt-dlp import successful')
    
    print('🎉 All imports successful!')
    
except Exception as e:
    import traceback
    print(f'❌ Import failed: {e}')
    print('Full traceback:')
    traceback.print_exc()
    exit(1)
"

# Continue only if imports succeeded
if [[ $? -ne 0 ]]; then
    error "Python imports failed. Please check the output above for details."
fi

# Build only if needed
cd "$PROJECT_ROOT"
if [[ ! -f "builddir/build.ninja" ]]; then
    log "🔨 Quick build with meson..."
    
    # Install meson if needed
    if ! command -v meson >/dev/null 2>&1; then
        log "Installing meson and ninja..."
        brew install meson ninja
    fi
    
    # Clean any existing builddir to avoid conflicts
    if [[ -d "builddir" ]]; then
        log "Cleaning existing build directory..."
        rm -rf builddir
    fi
    
    # Simple local build with verbose output for debugging
    log "Setting up meson build..."
    # Skip post-install hooks that require desktop-file-utils
    if ! meson setup builddir --prefix="$PWD/install" -Dwerror=false; then
        error "Meson setup failed"
    fi
    
    log "Compiling with meson..."
    if ! meson compile -C builddir; then
        error "Meson compile failed"
    fi
    
    # Try to install, but don't fail if post-install steps fail
    log "Installing with meson..."
    if ! meson install -C builddir; then
        warn "Meson install failed, but continuing (this is usually okay for development)"
        # Set paths for build directory instead
        export GSETTINGS_SCHEMA_DIR="$PWD/builddir/data"
        export XDG_DATA_DIRS="$PWD/builddir/data:/opt/homebrew/share:$XDG_DATA_DIRS"
    else
        # Set schema path for successful install
        export GSETTINGS_SCHEMA_DIR="$PWD/install/share/glib-2.0/schemas"
        export XDG_DATA_DIRS="$PWD/install/share:/opt/homebrew/share:$XDG_DATA_DIRS"
    fi
    
    log "✅ Build completed successfully"
else
    log "📋 Using existing build..."
    # Check if we have an install or just build
    if [[ -d "install/share/glib-2.0/schemas" ]]; then
        export GSETTINGS_SCHEMA_DIR="$PWD/install/share/glib-2.0/schemas"
        export XDG_DATA_DIRS="$PWD/install/share:/opt/homebrew/share:$XDG_DATA_DIRS"
    else
        export GSETTINGS_SCHEMA_DIR="$PWD/builddir/data"
        export XDG_DATA_DIRS="$PWD/builddir/data:/opt/homebrew/share:$XDG_DATA_DIRS"
    fi
fi

# Create simple runner script that uses virtual environment
cat > "$PROJECT_ROOT/run-video-downloader.sh" << EOF
#!/bin/bash
# Auto-generated runner for Video Downloader on macOS

# Get project directory
PROJECT_DIR="\$(cd "\$(dirname "\${BASH_SOURCE[0]}")" && pwd)"

# Activate virtual environment
source "\$PROJECT_DIR/.venv/bin/activate"

# Set up environment
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:\$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:\$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME="Adwaita"
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:\$DYLD_LIBRARY_PATH"
export GSETTINGS_SCHEMA_DIR="$GSETTINGS_SCHEMA_DIR"
export XDG_DATA_DIRS="$XDG_DATA_DIRS"

# Set Python path to find the installed modules
if [[ -d "\$PROJECT_DIR/install/share/video-downloader" ]]; then
    export PYTHONPATH="\$PROJECT_DIR/install/share/video-downloader:\$PYTHONPATH"
elif [[ -d "\$PROJECT_DIR/builddir/src" ]]; then
    export PYTHONPATH="\$PROJECT_DIR/builddir/src:\$PYTHONPATH"
else
    export PYTHONPATH="\$PROJECT_DIR/src:\$PYTHONPATH"
fi

# Add Homebrew to PATH
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "\$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "\$(/usr/local/bin/brew shellenv)"
fi

# Change to home directory (writable location)
cd "\$HOME"

# Run the application (using virtual environment python)
exec python -m video_downloader.main "\$@"
EOF

chmod +x "$PROJECT_ROOT/run-video-downloader.sh"

log "✅ Setup complete!"
echo ""
echo "🚀 To run Video Downloader:"
echo "   ./run-video-downloader.sh"
echo ""
echo "💡 Or run directly (remember to activate .venv first):"
echo "   source .venv/bin/activate && python -m video_downloader.main"
echo ""

# Ask if user wants to run it now
read -p "Run Video Downloader now? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    log "🚀 Starting Video Downloader..."
    exec "$PROJECT_ROOT/run-video-downloader.sh"
fi
