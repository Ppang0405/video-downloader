#!/bin/bash
# Auto-generated runner for Video Downloader on macOS

# Get project directory
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Activate virtual environment
source "$PROJECT_DIR/.venv/bin/activate"

# Set up environment
export PKG_CONFIG_PATH="/opt/homebrew/lib/pkgconfig:$PKG_CONFIG_PATH"
export GI_TYPELIB_PATH="/opt/homebrew/lib/girepository-1.0:$GI_TYPELIB_PATH"
export GTK_DATA_PREFIX="/opt/homebrew"
export GTK_THEME="Adwaita"
export DYLD_LIBRARY_PATH="/opt/homebrew/lib:$DYLD_LIBRARY_PATH"
export GSETTINGS_SCHEMA_DIR="$PROJECT_DIR/install/share/glib-2.0/schemas"
export XDG_DATA_DIRS="$PROJECT_DIR/install/share:/opt/homebrew/share:$XDG_DATA_DIRS"

# Set Python path to find the installed modules
if [[ -d "$PROJECT_DIR/install/share/video-downloader" ]]; then
    export PYTHONPATH="$PROJECT_DIR/install/share/video-downloader:$PYTHONPATH"
    export PKGDATADIR="$PROJECT_DIR/install/share/video-downloader"
elif [[ -d "$PROJECT_DIR/builddir/src" ]]; then
    export PYTHONPATH="$PROJECT_DIR/builddir/src:$PYTHONPATH"
    export PKGDATADIR="$PROJECT_DIR/builddir"
else
    export PYTHONPATH="$PROJECT_DIR/src:$PYTHONPATH"
    export PKGDATADIR="$PROJECT_DIR"
fi

# Add Homebrew to PATH
if [[ -f "/opt/homebrew/bin/brew" ]]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f "/usr/local/bin/brew" ]]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Change to home directory (writable location)
cd "$HOME"

# Run with proper setup like the official launcher
python -c "
import contextlib
import gettext
import locale
import os
import signal
import sys

# Set up like official launcher
pkgdatadir = '$PKGDATADIR'
sys.path.insert(1, pkgdatadir)
signal.signal(signal.SIGINT, signal.SIG_DFL)

# Set up locales
try:
    locale.setlocale(locale.LC_ALL, '')
except locale.Error:
    pass

# Set up GI versions before importing
import gi
gi.require_version('Gdk', '4.0')
gi.require_version('Gtk', '4.0') 
gi.require_version('Adw', '1')

# Load GResource
from gi.repository import Gio
resource_path = os.path.join(pkgdatadir, 'video-downloader.gresource')
if os.path.exists(resource_path):
    resource = Gio.Resource.load(resource_path)
    resource._register()
    print(f'✅ Loaded resources from {resource_path}')
else:
    print(f'⚠️  Resource file not found: {resource_path}')

# Run the app
from video_downloader import main
sys.exit(main.main('$PROJECT_DIR'))
"
