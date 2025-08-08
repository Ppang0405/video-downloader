# Video Downloader - Native macOS UI

This directory contains a **native macOS implementation** of Video Downloader using **PyObjC/Cocoa** for a truly native macOS look and feel.

## 🍎 **Why Native UI?**

The original GTK4/Libadwaita version works on macOS but looks like a Linux application. This native version provides:

- ✅ **Native macOS appearance** - Uses Cocoa controls and styling
- ✅ **macOS integration** - Proper menu bar, window chrome, keyboard shortcuts
- ✅ **Performance** - Native rendering, no cross-platform overhead
- ✅ **Reused logic** - Same yt-dlp download engine as original

## 🏗️ **Architecture**

```
┌─────────────────────────────────────┐
│           Native macOS UI           │
│        (PyObjC/Cocoa/WebKit)        │
├─────────────────────────────────────┤
│         DownloadHandler             │
│      (Bridge to existing logic)     │
├─────────────────────────────────────┤
│      Original Download Logic       │
│   (Downloader, Model, yt-dlp)      │
└─────────────────────────────────────┘
```

### **Key Components**

- **`VideoDownloaderApp`** - Main NSApplication class
- **`VideoDownloaderMainWindow`** - Main window controller with native controls
- **`DownloadHandler`** - Bridges native UI to existing download logic
- **`main.py`** - Application entry point

## 🚀 **Building & Running**

### **Quick Start**
```bash
./build-native.sh
```

This will:
1. Set up Python virtual environment
2. Install PyObjC and dependencies  
3. Create a native `.app` bundle
4. Optionally launch the app

### **Manual Build**
```bash
cd macos/native-ui
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python main.py
```

## 🎨 **Native Features**

### **UI Components**
- **NSTextField** - URL input with native styling
- **NSPopUpButton** - Mode/quality selection dropdowns
- **NSProgressIndicator** - Native progress bar
- **WKWebView** - Video preview with WebKit
- **NSOpenPanel** - Native folder selection dialog
- **NSAlert** - Native error/confirmation dialogs

### **macOS Integration**
- **Menu Bar** - Proper "Video Downloader" menu with About/Quit
- **Window Chrome** - Native title bar and controls
- **Keyboard Shortcuts** - ⌘Q to quit, ⌘N for new download
- **Dock Integration** - Proper app icon and dock menu

## 📦 **Dependencies**

- **PyObjC** - Python-Objective-C bridge
- **pyobjc-framework-Cocoa** - Cocoa framework bindings
- **pyobjc-framework-WebKit** - WebKit framework for preview
- **yt-dlp** - Video download engine (reused from original)
- **FFmpeg** - Media processing (system dependency)

## 🔧 **Development**

### **File Structure**
```
macos/native-ui/
├── main.py                    # Entry point
├── video_downloader_native.py # Main UI implementation
├── requirements.txt           # Python dependencies
├── build-native.sh           # Build script
└── build/                    # Output directory
    └── VideoDownloader.app   # Native app bundle
```

### **Adding Features**

The native UI implements the same `HandlerInterface` as the original GTK version, so you can:

1. **Add UI controls** in `VideoDownloaderMainWindow.setupUI()`
2. **Handle events** by adding action methods
3. **Bridge to logic** through `DownloadHandler` methods
4. **Extend functionality** by reusing existing `src/` components

### **Customization**

- **Styling** - Modify Cocoa control properties for custom appearance  
- **Layout** - Adjust frame rectangles for different window layouts
- **Icons** - Add proper app icon in build script
- **Menus** - Extend menu bar with additional functionality

## 🐛 **Known Limitations**

- **Login/Password dialogs** - Currently simplified (need proper input dialogs)
- **Playlist handling** - Basic implementation (could be enhanced)
- **Error handling** - Could be more robust
- **Icon** - No custom app icon yet
- **Notarization** - Not set up for App Store distribution

## 🔮 **Future Enhancements**

- [ ] Proper login/password dialogs with NSSecureTextField
- [ ] Drag & drop URL support
- [ ] Download queue management
- [ ] Custom app icon and bundle resources
- [ ] Code signing and notarization for distribution
- [ ] Preferences window with native settings
- [ ] Integration with macOS Notification Center
- [ ] Quick Look preview support

## 📝 **Comparison with GTK Version**

| Feature | GTK4/Libadwaita | Native Cocoa |
|---------|-----------------|--------------|
| **Look** | Linux-style | Native macOS |
| **Performance** | Good | Excellent |
| **Integration** | Limited | Full macOS |
| **Development** | Cross-platform | macOS-specific |
| **Bundle Size** | Larger | Smaller |
| **Maintenance** | Shared codebase | Separate UI |

The native version is ideal for users who prioritize **native macOS experience** over cross-platform consistency.
