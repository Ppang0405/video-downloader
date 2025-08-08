#!/bin/bash
set -euo pipefail

# Build script for native macOS Video Downloader
# Creates a proper .app bundle with native Cocoa UI

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
BUILD_DIR="$SCRIPT_DIR/build"
APP_NAME="VideoDownloader"

log() {
    echo "→ $1"
}

error() {
    echo "❌ $1" >&2
    exit 1
}

warn() {
    echo "⚠️  $1" >&2
}

# Check prerequisites
log "🔍 Checking prerequisites..."

if ! command -v python3 >/dev/null 2>&1; then
    error "Python 3 is required"
fi

if ! command -v ffmpeg >/dev/null 2>&1; then
    warn "FFmpeg not found - installing via Homebrew"
    if command -v brew >/dev/null 2>&1; then
        brew install ffmpeg
    else
        error "Please install FFmpeg manually"
    fi
fi

# Set up virtual environment
log "📦 Setting up Python environment..."
cd "$SCRIPT_DIR"

if [[ ! -d ".venv" ]]; then
    python3 -m venv .venv
fi

source .venv/bin/activate

# Install dependencies
log "⬇️  Installing dependencies..."
pip install -r requirements.txt

# Create .app bundle structure
log "🏗️  Creating .app bundle..."
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
FRAMEWORKS_DIR="$CONTENTS_DIR/Frameworks"

mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$FRAMEWORKS_DIR"

# Create Info.plist
cat > "$CONTENTS_DIR/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>com.github.unrud.VideoDownloader</string>
    <key>CFBundleName</key>
    <string>Video Downloader</string>
    <key>CFBundleVersion</key>
    <string>1.0.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>10.15</string>
    <key>NSPrincipalClass</key>
    <string>NSApplication</string>
</dict>
</plist>
EOF

# Create main executable script
cat > "$MACOS_DIR/$APP_NAME" << 'EOF'
#!/bin/bash
# Video Downloader Native macOS Launcher

# Get bundle directory
BUNDLE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RESOURCES_DIR="$BUNDLE_DIR/Resources"

# Set up Python path
export PYTHONPATH="$RESOURCES_DIR:$PYTHONPATH"

# Set up environment for native libraries
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"

# Change to a writable directory
cd "$HOME"

# Run the native app
exec "$RESOURCES_DIR/python/bin/python" "$RESOURCES_DIR/main.py" "$@"
EOF

chmod +x "$MACOS_DIR/$APP_NAME"

# Copy Python runtime and dependencies
log "📦 Bundling Python runtime..."
cp -R .venv "$RESOURCES_DIR/python"

# Copy source code
log "📋 Copying source code..."
cp main.py video_downloader_native.py __init__.py downloader_native.py yt_dlp_slave_native.py "$RESOURCES_DIR/"

# Note: We're using native downloader, no need for original GTK-dependent files

# Create app icon (simple for now)
log "🎨 Creating app icon..."
# You could add a proper icon here, for now we'll skip it

# Fix permissions
log "🔧 Setting permissions..."
find "$APP_BUNDLE" -type f -name "*.py" -exec chmod 644 {} \;
find "$APP_BUNDLE" -type f -name "python*" -exec chmod 755 {} \;
chmod 755 "$MACOS_DIR/$APP_NAME"

log "✅ Native macOS app built successfully!"
echo ""
echo "📱 App bundle created: $APP_BUNDLE"
echo ""
echo "🚀 To run:"
echo "   open '$APP_BUNDLE'"
echo ""
echo "📦 To create DMG:"
echo "   hdiutil create -srcfolder '$APP_BUNDLE' '$BUILD_DIR/$APP_NAME.dmg'"
echo ""

# Optionally open the app
read -p "🚀 Open the app now? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    open "$APP_BUNDLE"
fi
