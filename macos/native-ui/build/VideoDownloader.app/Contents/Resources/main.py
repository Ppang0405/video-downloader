#!/usr/bin/env python3
"""
Video Downloader Native macOS UI
Main application entry point using PyObjC/Cocoa
"""

import signal
import sys
from pathlib import Path

# Add the project root to Python path to import existing logic
project_root = Path(__file__).parent.parent.parent
sys.path.insert(0, str(project_root / "src"))

try:
    import objc
    from Cocoa import *
    from Foundation import *
    from WebKit import *
except ImportError as e:
    print(f"❌ PyObjC not available: {e}")
    print("Install with: pip install pyobjc")
    sys.exit(1)

from video_downloader_native import VideoDownloaderApp


def main():
    """Main entry point"""
    # Handle signals gracefully
    signal.signal(signal.SIGTERM, lambda *_: sys.exit(0))
    signal.signal(signal.SIGINT, lambda *_: sys.exit(0))

    # Create and run the native macOS app
    app = VideoDownloaderApp.alloc().init()
    app.run()


if __name__ == "__main__":
    main()
