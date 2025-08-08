# Architecture Documentation

## 🏗️ System Architecture Overview

Video Downloader follows a multi-layered architecture with clear separation between the user interface, business logic, and download engine. The system is designed around a parent-child process model with RPC communication for robust operation.

```mermaid
graph TD
    A[User Interface Layer] --> B[Business Logic Layer]
    B --> C[Download Engine Layer]
    B --> D[Settings & Storage Layer]
    C --> E[External Tools Layer]
    
    A1[GTK4/Libadwaita Widgets] --> A
    A2[Window Management] --> A
    A3[Event Handling] --> A
    
    B1[Model State Machine] --> B
    B2[Download Orchestration] --> B
    B3[Authentication Handling] --> B
    
    C1[yt-dlp Integration] --> C
    C2[RPC Communication] --> C
    C3[Process Management] --> C
    
    D1[GSettings] --> D
    D2[File Management] --> D
    D3[Path Utilities] --> D
    
    E1[FFmpeg] --> E
    E2[yt-dlp] --> E
    E3[System Tools] --> E
```

## 🔄 Process Architecture

### Multi-Process Design

The application uses a sophisticated parent-child process architecture:

```mermaid
sequenceDiagram
    participant UI as Main GUI Process
    participant DL as Download Process
    participant YT as yt-dlp
    participant FF as FFmpeg
    
    UI->>DL: Start download (RPC)
    DL->>YT: Initialize yt-dlp
    YT->>DL: Progress updates
    DL->>UI: Progress (RPC)
    YT->>FF: Post-processing
    FF->>YT: Processed file
    YT->>DL: Download complete
    DL->>UI: Finished (RPC)
```

### Process Benefits
- **Isolation**: Download failures don't crash the GUI
- **Security**: Limited privileges for download processes
- **Stability**: Individual downloads can be terminated cleanly
- **Scalability**: Multiple downloads can run independently

## 🎨 UI Architecture

### GTK4/Libadwaita Stack

```mermaid
graph TB
    App[Application]
    Win[Window]
    Stack[AdwViewStack]
    
    App --> Win
    Win --> Stack
    
    Stack --> Start[Start Page]
    Stack --> Download[Download Page]
    Stack --> Success[Success Page]
    Stack --> Error[Error Page]
    
    Start --> AudioPage[Audio Mode]
    Start --> VideoPage[Video Mode]
    
    Download --> Progress[Progress Bar]
    Download --> Thumbnails[Thumbnail Carousel]
    Download --> Info[Download Info]
```

### State Management

The UI follows a finite state machine pattern:

```mermaid
stateDiagram-v2
    [*] --> start
    start --> prepare : download_clicked
    prepare --> download : validation_success
    prepare --> start : validation_failed
    download --> success : download_complete
    download --> error : download_failed
    download --> cancel : user_cancel
    cancel --> start : cleanup_complete
    success --> start : back_clicked
    error --> start : back_clicked
```

## 📡 Communication Architecture

### RPC System

The application uses a custom RPC (Remote Procedure Call) system for parent-child communication:

```python
# RPC Message Format
{
    "method": "on_progress",
    "params": {
        "filename": "video.mp4",
        "progress": 0.75,
        "bytes_": 1024000,
        "bytes_total": 1365333,
        "eta": 30,
        "speed": 102400
    }
}
```

### Interface Definitions

#### HandlerInterface (Parent → Child)
- `get_download_dir() → str`
- `get_url() → str`
- `get_mode() → str`
- `get_resolution() → int`
- `get_prefer_mpeg() → bool`
- `get_automatic_subtitles() → List[str]`

#### HandlerInterface (Child → Parent)
- `on_progress(filename, progress, bytes_, bytes_total, eta, speed)`
- `on_download_start(playlist_index, playlist_count, title)`
- `on_download_finished(filename)`
- `on_error(message)`
- `on_playlist_request() → bool`
- `on_login_request() → Tuple[str, str]`
- `on_password_request() → str`

## 🔧 Component Architecture

### Model-View Pattern

```mermaid
graph LR
    Model[Model State]
    View[Window/UI]
    Controller[Actions]
    
    Model -.->|Property Binding| View
    View -->|User Events| Controller
    Controller -->|State Changes| Model
    
    Model --> Downloader[Download Manager]
    Model --> Settings[GSettings]
```

### Property Binding System

The application uses GObject property bindings for reactive UI updates:

```python
# Example property binding
PropertyBinding(
    self.model, 'download-progress',
    self.progress_widget, 'fraction'
)
```

## 🗄️ Data Architecture

### Settings Management

```mermaid
graph TD
    GSettings[GSettings Schema]
    Model[Model Properties]
    UI[UI Widgets]
    
    GSettings -.->|Bind| Model
    Model -.->|Bind| UI
    UI -->|User Input| Model
    Model -->|Persist| GSettings
```

### File Organization

```
~/.var/app/com.github.unrud.VideoDownloader/  (Flatpak)
├── config/glib-2.0/settings/keyfile         # Settings storage
├── cache/                                    # Temporary files
└── data/                                     # User data

~/Downloads/VideoDownloader/                  # Default download location
├── video1.mp4
├── video2.mp3
└── playlist/
    ├── video1.mp4
    └── video2.mp4
```

## 🔐 Security Architecture

### Sandboxing

- **Flatpak Sandbox**: Restricted filesystem and network access
- **Process Isolation**: Download processes run with limited privileges
- **Controlled Dependencies**: Verified external tool access

### Permission Model

```yaml
# Flatpak permissions
filesystem:
  - xdg-download/VideoDownloader:create  # Download folder access
network: true                           # Internet access for downloads
share:
  - ipc                                 # GUI framework requirements
socket:
  - wayland                            # Display server access
  - fallback-x11                       # X11 fallback
```

## ⚡ Performance Architecture

### Async Operations

```mermaid
graph TD
    UI[UI Thread]
    Async[Async Operations]
    Background[Background Processes]
    
    UI --> Async
    Async --> Background
    Background -.->|Callbacks| Async
    Async -.->|Property Updates| UI
```

### Resource Management

- **Memory**: Efficient GObject lifecycle management
- **CPU**: Background processing for downloads
- **Storage**: Temporary file cleanup and organization
- **Network**: Connection pooling and retry logic

## 🧩 Plugin Architecture

### Post-Processor System

```mermaid
graph LR
    Input[Downloaded File]
    Subtitle[Subtitle Converter]
    Thumbnail[Thumbnail Converter]
    Metadata[Metadata Processor]
    Output[Final File]
    
    Input --> Subtitle
    Subtitle --> Thumbnail
    Thumbnail --> Metadata
    Metadata --> Output
```

### Extensibility Points

- **Custom Post-Processors**: Plugin-like architecture for file processing
- **Format Handlers**: Extensible format support
- **Authentication Modules**: Pluggable authentication methods
- **UI Themes**: Customizable appearance through CSS

## 📈 Scalability Considerations

### Concurrent Downloads

- **Global Locks**: Prevent filename conflicts
- **Resource Limits**: Configurable concurrent download limits
- **Queue Management**: Download queue with prioritization

### Memory Management

- **Lazy Loading**: UI elements loaded on demand
- **Resource Cleanup**: Automatic cleanup of temporary files
- **GC Optimization**: Proper object lifecycle management

This architecture provides a solid foundation for maintainability, extensibility, and user experience while ensuring robust operation across different deployment scenarios.
