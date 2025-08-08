#!/bin/bash
# Simple runner for the native macOS UI

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

log() {
    echo "→ $1"
}

# Setup virtual environment
log "🔧 Setting up environment..."
cd "$SCRIPT_DIR"

if [[ ! -d ".venv" ]]; then
    log "Creating virtual environment..."
    python3 -m venv .venv
fi

source .venv/bin/activate

# Install dependencies if needed
if [[ ! -f ".venv/pyvenv.cfg" ]] || ! pip show pyobjc >/dev/null 2>&1; then
    log "📦 Installing dependencies..."
    pip install -r requirements.txt
fi

# Set up environment
export PATH="/opt/homebrew/bin:$PATH"
export PYTHONPATH="$PROJECT_ROOT/src:$PYTHONPATH"

# Run the native app
log "🚀 Starting Video Downloader (Native UI)..."
python main.py
