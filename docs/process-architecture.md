# Process Architecture Documentation

## 🔄 Multi-Process Design Overview

Video Downloader implements a sophisticated multi-process architecture that separates the user interface from the download engine, providing isolation, stability, and security benefits.

## 🏗️ Process Hierarchy

```mermaid
graph TD
    Main[Main GUI Process] --> Child[Download Process]
    Child --> YtDlp[yt-dlp Process]
    Child --> FFmpeg[FFmpeg Process]
    Child --> Other[Other Utilities]
    
    Main -.->|RPC Commands| Child
    Child -.->|Progress Updates| Main
    
    subgraph "Process Group"
        Child
        YtDlp
        FFmpeg
        Other
    end
```

## 📡 Inter-Process Communication

### RPC Protocol Design

The application uses a custom JSON-RPC-inspired protocol for communication between the main GUI process and download subprocess.

#### Message Format
```json
{
    "method": "method_name",
    "params": {
        "param1": "value1",
        "param2": 123
    }
}
```

#### Communication Channels
- **stdin/stdout**: Primary RPC communication
- **stderr**: Debug output and logging
- **Process signals**: Termination and control

### RPC Method Categories

#### Parent → Child (Requests)
```python
# Configuration queries
get_download_dir() → str
get_url() → str  
get_mode() → str
get_resolution() → int
get_prefer_mpeg() → bool
get_automatic_subtitles() → List[str]
```

#### Child → Parent (Notifications)
```python
# Progress updates
on_progress(filename, progress, bytes_, bytes_total, eta, speed)
on_download_start(playlist_index, playlist_count, title)
on_download_finished(filename)

# User interaction requests
on_playlist_request() → bool
on_login_request() → Tuple[str, str]
on_password_request() → str

# Status updates
on_error(message)
on_pulse()  # Keep-alive signal
```

## 🔧 Process Management

### Subprocess Creation

#### Isolation Setup
```python
# Create isolated process group
self._process = subprocess.Popen(
    [sys.executable, '-u', '-m', 'video_downloader.downloader'],
    stdin=subprocess.PIPE,
    stdout=subprocess.PIPE, 
    stderr=subprocess.PIPE,
    env={**os.environ, **extra_env},
    universal_newlines=True,
    preexec_fn=os.setpgrp  # Create new process group
)
```

#### Benefits of Isolation
- **Signal Protection**: Child processes don't receive terminal signals (SIGINT, etc.)
- **Resource Cleanup**: Easy identification and termination of child processes
- **Fault Isolation**: Download failures don't crash the GUI
- **Security**: Limited privileges for download operations

### Process Lifecycle

```mermaid
sequenceDiagram
    participant GUI as Main Process
    participant DL as Download Process
    participant YT as yt-dlp
    
    GUI->>DL: spawn subprocess
    GUI->>DL: RPC: get_url()
    DL->>GUI: RPC response: URL
    GUI->>DL: RPC: get_download_dir()
    DL->>GUI: RPC response: directory
    
    DL->>YT: initialize yt-dlp
    YT->>DL: progress callback
    DL->>GUI: RPC: on_progress(...)
    
    YT->>DL: download complete
    DL->>GUI: RPC: on_download_finished(...)
    DL->>DL: cleanup and exit
    GUI->>GUI: process cleanup
```

### Termination Handling

#### Graceful Shutdown
```python
def cancel(self):
    assert self._process
    self._process.terminate()  # SIGTERM for graceful shutdown
    if self._pending_response:
        self._pending_response.cancel()
```

#### Forced Cleanup
```python
def _finish_process_and_kill_pgrp(self):
    try:
        process.terminate()  # Graceful termination
        process.wait()
    except BaseException:
        process.kill()       # Force termination
        process.wait()
    finally:
        # Kill any remaining children
        with contextlib.suppress(OSError):
            os.killpg(process.pid, signal.SIGKILL)
```

## 🔄 Asynchronous Operations

### Non-Blocking I/O

#### File Descriptor Management
```python
# Set non-blocking mode for real-time communication
fcntl.fcntl(self._process.stdout, fcntl.F_SETFL, os.O_NONBLOCK)
fcntl.fcntl(self._process.stderr, fcntl.F_SETFL, os.O_NONBLOCK)

# Integrate with GTK main loop
GLib.unix_fd_add_full(
    GLib.PRIORITY_DEFAULT_IDLE,
    self._process.stdout.fileno(),
    GLib.IOCondition.IN,
    self._on_process_stdout,
    self._process
)
```

#### Challenges and Solutions

**Unicode Decoding Issues**:
```python
# WARNING: O_NONBLOCK can break multibyte decoding
# Problem: Buffer might contain partial UTF-8 sequences
# Solution: Accumulate data until complete lines are available
process.stdout_remainder += s
*lines, process.stdout_remainder = _SPLITLINES_RE.split(
    process.stdout_remainder)
```

**Line Splitting Edge Cases**:
```python
# Problem: `b'\r'` might be split from `b'\r\n'`
# Solution: Custom regex-based line splitting
_SPLITLINES_RE = re.compile(rb'\r\n|\r|\n')
```

### Response Handling

#### Synchronous vs Asynchronous
```python
# Synchronous response (immediate)
def get_url(self):
    return self.url

# Asynchronous response (requires user interaction)  
def on_playlist_request(self):
    response = AsyncResponse()
    # ... show dialog, set response later
    return response
```

#### Pending Response Management
```python
# Only one pending response allowed at a time
if self._pending_response:
    raise RuntimeError('request during pending request')

# Track async responses
if isinstance(result, AsyncResponse):
    self._pending_response = result
    result.add_done_callback(self._pending_response_callback)
```

## 🛡️ Security Architecture

### Process Isolation Benefits

#### Privilege Separation
- **GUI Process**: Runs with standard user privileges
- **Download Process**: Limited to download operations
- **yt-dlp**: Further isolated through subprocess

#### Attack Surface Reduction
```python
# Redirect stdin/stdout to prevent interference
with open(os.devnull, 'r+') as devnull:
    os.dup2(devnull.fileno(), sys.stdin.fileno())
    os.dup2(devnull.fileno(), sys.stdout.fileno())
```

#### Resource Limits
- Download processes can be terminated without affecting GUI
- Memory usage isolated between processes
- Network access limited to download operations

### Sandboxing Integration

#### Flatpak Sandbox
```json
// Limited filesystem access
"--filesystem=xdg-download/VideoDownloader:create"

// Network access for downloads only
"--share=network"

// No arbitrary process spawning
```

#### Process Group Management
```python
# Terminate entire process group on cleanup
os.killpg(process.pid, signal.SIGKILL)
```

## ⚡ Performance Considerations

### Communication Overhead

#### Optimization Strategies
- **Rate Limiting**: Progress updates limited to 1 Hz
- **Batching**: Multiple property updates in single transaction
- **Efficient Serialization**: JSON for structured data

#### Memory Management
```python
# Cleanup file descriptors
os.set_inheritable(input_file.fileno(), False)
os.set_inheritable(output_file.fileno(), False)

# Prevent fd leaks to children
with open(os.devnull, 'r+') as devnull:
    # Redirect standard streams
```

### Resource Monitoring

#### Process Health Checking
```python
def on_pulse(self):
    """Keep-alive signal from download process"""
    assert self.state in ['download', 'cancel']
    self.emit('download-pulse')
```

#### Error Recovery
```python
# Handle subprocess failures gracefully
if pipe_closed or failure:
    returncode = self._finish_process_and_kill_pgrp()
    if self._pending_response:
        self._pending_response.cancel()
    self._handler.on_finished(returncode == 0 and not failure)
```

## 🔍 Debugging and Monitoring

### Debug Output Streams

#### Structured Logging
```python
# yt-dlp output tagged for filtering
g_log('yt-dlp', GLib.LogLevelFlags.LEVEL_DEBUG, '%s', line)

# Application-specific debug categories
G_MESSAGES_DEBUG=yt-dlp,gobject-ref ./video-downloader
```

#### RPC Message Tracing
```python
# Log failed RPC requests
g_log(None, GLib.LogLevelFlags.LEVEL_CRITICAL,
      'failed request %r\n%s', request_line, traceback.format_exc())
```

### Process Monitoring

#### State Tracking
- Track active downloads per process
- Monitor resource usage
- Detect hung processes

#### Cleanup Verification
```python
# Ensure proper cleanup
assert self._active_download_lock is None
assert self._process is None
```

## 🧩 Extension Points

### Custom Process Handlers

#### Interface Implementation
```python
class CustomHandler(HandlerInterface):
    def get_url(self) -> Response[str]:
        return self.custom_url_source()
    
    def on_progress(self, filename, progress, bytes_, bytes_total, eta, speed):
        # Custom progress handling
        pass
```

#### Process Factory Pattern
```python
def create_downloader(handler_type):
    if handler_type == 'yt-dlp':
        return YoutubeDLSlave(handler)
    elif handler_type == 'custom':
        return CustomDownloader(handler)
```

This process architecture provides a robust foundation for reliable, secure, and maintainable video downloading operations while maintaining excellent user experience through responsive UI and comprehensive error handling.
