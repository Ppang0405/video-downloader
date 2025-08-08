"""
Native macOS downloader - GTK/GI-free version
Adapted from the original video_downloader.downloader
"""

import fcntl
import os
import re
import subprocess
import sys
import threading
import time
import typing
from pathlib import Path

# Remove GI dependency - we'll implement Response ourselves
class Response:
    """Simple response class to replace GI-based version"""
    
    def __init__(self, value=None):
        self.value = value
        self._callbacks = []
        
    def set_value(self, value):
        self.value = value
        for callback in self._callbacks:
            callback(value)
            
    def connect(self, signal, callback):
        if signal == "notify::value":
            self._callbacks.append(callback)


# Maximum supported resolution by yt-dlp
MAX_RESOLUTION = 8192

# Regular expression to split lines that considers different line endings.
# Splits `b'abc\n'` to `[b'abc']` instead of `[b'abc', b'']`
_SPLITLINES_RE = re.compile(rb'\r\n|\r|\n')


class Downloader:
    def __init__(self, handler):
        self._handler = handler
        self._process = None
        self._pending_response = None

    def destroy(self):
        self._handler = None
        if self._process:
            self._finish_process_and_kill_pgrp()

    def cancel(self):
        assert self._process
        self._process.terminate()
        if self._pending_response:
            self._pending_response.cancel()

    def start(self):
        assert not self._process
        extra_env = {'PYTHONPATH': os.pathsep.join(sys.path)}
        
        # For native UI, we'll run the yt-dlp slave directly
        # Start child process in its own process group
        slave_script = Path(__file__).parent / "yt_dlp_slave_native.py"
        
        self._process = subprocess.Popen(
            [sys.executable, '-u', str(slave_script)],
            stdin=subprocess.PIPE, stdout=subprocess.PIPE,
            stderr=subprocess.PIPE, env={**os.environ, **extra_env},
            universal_newlines=True, preexec_fn=os.setpgrp)
            
        # Set non-blocking mode
        fcntl.fcntl(self._process.stdout, fcntl.F_SETFL, os.O_NONBLOCK)
        fcntl.fcntl(self._process.stderr, fcntl.F_SETFL, os.O_NONBLOCK)
        self._process.stdout_remainder = self._process.stderr_remainder = b''
        
        # Start monitoring in separate threads
        threading.Thread(target=self._monitor_process, daemon=True).start()

    def _monitor_process(self):
        """Monitor the download process"""
        try:
            # Simple RPC communication
            import json
            
            while self._process and self._process.poll() is None:
                # Read from stdout
                try:
                    line = self._process.stdout.readline()
                    if line:
                        try:
                            data = json.loads(line.strip())
                            self._handle_message(data)
                        except json.JSONDecodeError:
                            pass
                except:
                    pass
                    
                time.sleep(0.1)
                
        except Exception as e:
            if self._handler:
                self._handler.on_error(str(e))
        finally:
            if self._handler:
                self._handler.on_finished(True)

    def _handle_message(self, data):
        """Handle messages from the download process"""
        if not self._handler:
            return
            
        msg_type = data.get('type')
        
        if msg_type == 'error':
            self._handler.on_error(data.get('message', 'Unknown error'))
        elif msg_type == 'progress':
            self._handler.on_progress(
                data.get('filename', ''),
                data.get('progress', 0.0),
                data.get('bytes', 0),
                data.get('bytes_total', 0),
                data.get('eta', 0),
                data.get('speed', 0)
            )
        elif msg_type == 'download_start':
            self._handler.on_download_start(
                data.get('playlist_index', 1),
                data.get('playlist_count', 1),
                data.get('title', '')
            )
        elif msg_type == 'download_finished':
            self._handler.on_download_finished(data.get('filename', ''))

    def _finish_process_and_kill_pgrp(self):
        """Clean up the process"""
        if self._process:
            try:
                self._process.terminate()
                self._process.wait(timeout=5)
            except:
                try:
                    self._process.kill()
                except:
                    pass
            self._process = None


class HandlerInterface:
    """Interface that handlers must implement"""
    
    def get_download_dir(self) -> str:
        raise NotImplementedError

    def get_prefer_mpeg(self) -> bool:
        raise NotImplementedError

    def get_automatic_subtitles(self) -> typing.List[str]:
        raise NotImplementedError

    def get_url(self) -> str:
        raise NotImplementedError

    def get_mode(self) -> str:
        raise NotImplementedError

    def get_resolution(self) -> int:
        raise NotImplementedError

    def on_playlist_request(self) -> bool:
        raise NotImplementedError

    def on_login_request(self) -> typing.Tuple[str, str]:
        raise NotImplementedError

    def on_password_request(self) -> str:
        raise NotImplementedError

    def on_error(self, msg: str) -> None:
        raise NotImplementedError

    def on_progress(self, filename: str, progress: float, bytes_: int,
                    bytes_total: int, eta: int, speed: int) -> None:
        raise NotImplementedError

    def on_download_start(self, playlist_index: int, playlist_count: int,
                          title: str) -> None:
        raise NotImplementedError

    def on_download_lock(self, name: str) -> bool:
        """Lock gets released by `on_download_finished` or process termination."""
        raise NotImplementedError

    def on_download_thumbnail(self, thumbnail: str) -> None:
        raise NotImplementedError

    def on_download_finished(self, filename: str) -> None:
        raise NotImplementedError

    def on_pulse(self) -> None:
        raise NotImplementedError

    def on_finished(self, success: bool) -> None:
        raise NotImplementedError
