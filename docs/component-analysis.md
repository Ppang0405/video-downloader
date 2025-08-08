# Component Analysis

## 📂 Code Structure Overview

The Video Downloader codebase is organized into logical modules with clear responsibilities and well-defined interfaces.

```
src/
├── main.py                    # Application entry point
├── window.py                  # Main window implementation  
├── model.py                   # Business logic and state management
├── about_dialog.py            # About dialog
├── authentication_dialog.py   # Login/password dialogs
├── playlist_dialog.py         # Playlist confirmation dialog
├── shortcuts_dialog.py        # Keyboard shortcuts help
├── downloader/               # Download engine module
│   ├── __init__.py          # Downloader class and interfaces
│   ├── __main__.py          # Download subprocess entry point
│   ├── yt_dlp_slave.py      # yt-dlp integration layer
│   └── yt_dlp_monkey_patch.py # yt-dlp customizations
└── util/                     # Utility modules
    ├── connection.py         # Signal/property binding utilities
    ├── path.py              # File path utilities
    ├── response.py          # Async response handling
    └── rpc.py               # RPC communication system
```

## 🎯 Core Components

### 1. Application Layer (`main.py`)

#### `Application` Class
```python
class Application(Adw.Application):
    def __init__(self):
        super().__init__(application_id='com.github.unrud.VideoDownloader',
                         flags=Gio.ApplicationFlags.FLAGS_NONE)
```

**Responsibilities:**
- Application lifecycle management
- Command-line argument processing
- Settings binding and persistence
- Window creation and management
- Global action handling

**Key Features:**
- URL prefill via command-line (`--url` parameter)
- Multi-window support
- Settings persistence through GSettings
- Clean shutdown handling

**Design Patterns:**
- Singleton application instance
- Command pattern for actions
- Observer pattern for settings

### 2. UI Layer (`window.py`)

#### `Window` Class
```python
@Gtk.Template(resource_path='/com/github/unrud/VideoDownloader/window.ui')
class Window(Adw.ApplicationWindow, HandlerInterface):
```

**Responsibilities:**
- User interface presentation and interaction
- State visualization and transitions
- Progress reporting and feedback
- Dialog management and coordination

**Key Components:**

##### State Management
- **Stack-based UI**: `AdwViewStack` for different app states
- **Mode switching**: Audio/Video download modes
- **Progress tracking**: Real-time download progress display

##### UI Binding System
```python
# Property binding example
PropertyBinding(
    self.model, 'download-progress',
    self.download_progress_wdg, 'fraction'
)
```

##### Event Handling
- **Action-based**: GTK actions for user interactions
- **Signal-driven**: GObject signals for state changes
- **Rate-limited**: Performance optimization for frequent updates

**Design Patterns:**
- Template method (GTK templates)
- Observer pattern (property bindings)
- State machine (UI state transitions)

### 3. Business Logic (`model.py`)

#### `Model` Class
```python
class Model(GObject.GObject, downloader.HandlerInterface):
```

**Responsibilities:**
- Application state management
- Download orchestration
- Settings coordination
- Business rule enforcement

**State Machine Implementation:**
```python
@staticmethod
def _is_valid_state_transition(state, next_state):
    if next_state == 'start':
        return state not in ['start', 'download']
    if next_state == 'prepare':
        return state == 'start'
    # ... additional state validation
```

**Key Features:**

##### Download Management
- **Global locking**: Prevent filename conflicts
- **State validation**: Enforce valid state transitions
- **Error handling**: Graceful error recovery

##### Settings Integration
```python
# Settings binding example
self.settings.bind('download-folder', model, 'download-folder',
                   Gio.SettingsBindFlags.DEFAULT)
```

**Design Patterns:**
- State machine pattern
- Command pattern (actions)
- Observer pattern (GObject properties)

### 4. Download Engine (`downloader/`)

#### Core Architecture

##### `Downloader` Class (`__init__.py`)
```python
class Downloader:
    def __init__(self, handler):
        self._handler = handler
        self._process = None
        self._pending_response = None
```

**Responsibilities:**
- Subprocess lifecycle management
- RPC communication coordination
- Process supervision and cleanup

**Process Management:**
```python
# Process creation with isolation
self._process = subprocess.Popen(
    [sys.executable, '-u', '-m', 'video_downloader.downloader'],
    stdin=subprocess.PIPE, stdout=subprocess.PIPE,
    stderr=subprocess.PIPE, preexec_fn=os.setpgrp
)
```

##### `YoutubeDLSlave` Class (`yt_dlp_slave.py`)
```python
class YoutubeDLSlave:
    def __init__(self, handler):
        self._handler = handler
        self.ydl_opts = {
            'logger': self,
            'progress_hooks': [self._on_progress],
            # ... configuration options
        }
```

**Responsibilities:**
- yt-dlp integration and configuration
- Download progress monitoring
- File processing and conversion
- Error handling and retry logic

**Key Features:**

##### Smart Playlist Detection
```python
# Test for playlist vs single video
self.ydl_opts['playlistend'] = 2
info_testplaylist, skipped_testplaylist = self._load_playlist(url)
self.ydl_opts['noplaylist'] = True
info_noplaylist, skipped_noplaylist = self._load_playlist(url)
```

##### Post-Processing Pipeline
```python
self.extra_postprocessors = [
    (ThumbnailConverterPP(self._handler.on_download_thumbnail), 'before_dl'),
    (SubtitlesConverterPP(), 'before_dl')
]
```

**Design Patterns:**
- Template method (download workflow)
- Strategy pattern (format selection)
- Chain of responsibility (post-processors)

### 5. Utility Modules (`util/`)

#### Connection Management (`connection.py`)

##### `PropertyBinding` Class
```python
class PropertyBinding:
    def __init__(self, obj_a, prop_a, obj_b=None, prop_b=None,
                 func_a_to_b=None, func_b_to_a=None, bi=False):
```

**Features:**
- Bidirectional property synchronization
- Custom transformation functions
- Automatic cleanup on object destruction

##### `SignalConnection` Class
```python
class SignalConnection:
    def __init__(self, obj, signal, callback, *args, no_args=False):
```

**Features:**
- Automatic signal disconnection
- Argument handling and transformation
- Memory leak prevention

#### RPC System (`rpc.py`)

##### `RpcClient` Class
```python
class RpcClient:
    def __init__(self, output_file, input_file):
        self._output_file = output_file
        self._input_file = input_file
```

**Protocol Implementation:**
```python
def handle_rpc_request(interface_cls, handler, request_line):
    request = json.loads(request_line)
    method_name = request['method']
    params = request.get('params', {})
    
    method = getattr(handler, method_name)
    return method(**params)
```

**Design Patterns:**
- Remote proxy pattern
- Request-response protocol
- JSON-RPC inspired communication

## 🔗 Component Interactions

### Startup Sequence

```mermaid
sequenceDiagram
    participant Main as main.py
    participant App as Application
    participant Win as Window
    participant Model as Model
    participant DL as Downloader
    
    Main->>App: Create application
    App->>Win: Create window
    Win->>Model: Create model
    Model->>DL: Create downloader
    App->>Win: Apply settings bindings
    Win->>Model: Setup property bindings
    Model->>App: Register actions
```

### Download Flow

```mermaid
sequenceDiagram
    participant UI as Window
    participant Model as Model
    participant DL as Downloader
    participant Slave as yt-dlp Slave
    
    UI->>Model: download action
    Model->>Model: state = 'prepare'
    Model->>DL: start()
    DL->>Slave: spawn subprocess
    Slave->>DL: progress updates (RPC)
    DL->>Model: on_progress()
    Model->>UI: property updates
    Slave->>DL: download complete
    DL->>Model: on_finished()
    Model->>Model: state = 'success'
```

## 🏗️ Design Patterns Summary

### Architecture Patterns
- **Model-View-Controller**: Clear separation of concerns
- **Observer Pattern**: Property bindings and signal connections
- **State Machine**: UI and download state management

### Creational Patterns
- **Factory Method**: Dialog creation
- **Singleton**: Application instance

### Structural Patterns
- **Adapter**: RPC communication interface
- **Facade**: Simplified downloader interface
- **Proxy**: Remote process communication

### Behavioral Patterns
- **Command**: Action system
- **Chain of Responsibility**: Post-processor pipeline
- **Strategy**: Format selection algorithms
- **Template Method**: Download workflow

## 📊 Code Quality Metrics

### Complexity Analysis
- **Cyclomatic Complexity**: Generally low, with clear control flow
- **Coupling**: Loose coupling through interfaces
- **Cohesion**: High cohesion within modules

### Maintainability Features
- **Interface Segregation**: Clear, focused interfaces
- **Dependency Injection**: Handler interfaces for testability
- **Error Handling**: Comprehensive exception management
- **Logging**: Structured logging throughout

### Testing Considerations
- **Testable Architecture**: Clear interfaces and dependency injection
- **Isolation**: Process-based isolation for integration testing
- **Mocking Points**: Well-defined interface boundaries

This component analysis reveals a well-structured codebase with clear separation of concerns, appropriate use of design patterns, and strong maintainability characteristics.
