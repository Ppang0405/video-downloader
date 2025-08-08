#!/usr/bin/env python3
"""
Native macOS yt-dlp slave - GTK/GI-free version
Simplified version that communicates via JSON over stdout/stdin
"""

import json
import os
import sys
import glob
from pathlib import Path

try:
    import yt_dlp
except ImportError:
    print(json.dumps({"type": "error", "message": "yt-dlp not available"}))
    sys.exit(1)


class NativeYoutubeDLSlave:
    """Simplified yt-dlp slave for native macOS UI"""
    
    def __init__(self):
        self._skipped_count = 0
        self.ydl_opts = {
            'logger': self,
            'logtostderr': True,
            'no_color': True,
            'progress_hooks': [self._on_progress],
            'fixup': 'detect_or_warn',
            'ignoreerrors': True,
            'retries': 10,
            'fragment_retries': 10,
            'subtitleslangs': ['all'],
            'subtitlesformat': 'vtt/best',
            'keepvideo': True,
            'allow_playlist_files': False,
            'outtmpl': '%(id)s.%(format_id)s.%(ext)s',
            'postprocessors': [
                {'key': 'FFmpegMetadata'},
                {'key': 'FFmpegEmbedSubtitle'},
                {'key': 'XAttrMetadata'}
            ]
        }
        
        # Read config from environment or default values
        self.download_dir = os.environ.get('DOWNLOAD_DIR', str(Path.home() / "Downloads"))
        self.mode = os.environ.get('DOWNLOAD_MODE', 'audio')
        self.resolution = int(os.environ.get('DOWNLOAD_RESOLUTION', '1080'))
        self.url = os.environ.get('DOWNLOAD_URL', '')
        
        if self.mode == 'audio':
            self.ydl_opts['format'] = 'bestaudio/best'
            self.ydl_opts['postprocessors'].append({
                'key': 'FFmpegExtractAudio',
                'preferredcodec': 'mp3',
                'preferredquality': '192',
            })
        else:
            # Video mode
            if self.resolution == 0:  # Best quality
                self.ydl_opts['format'] = 'best[ext=mp4]/best'
            else:
                self.ydl_opts['format'] = f'best[height<={self.resolution}][ext=mp4]/best[height<={self.resolution}]/best[ext=mp4]/best'

    def _on_progress(self, d):
        """Handle download progress"""
        if d['status'] not in ['downloading', 'finished']:
            return
            
        filename = d.get('filename', '')
        if filename:
            filename = os.path.basename(filename)
            
        if d['status'] == 'downloading':
            progress = 0.0
            bytes_downloaded = d.get('downloaded_bytes', 0)
            bytes_total = d.get('total_bytes') or d.get('total_bytes_estimate', 0)
            
            if bytes_total > 0:
                progress = bytes_downloaded / bytes_total
                
            speed = d.get('speed', 0) or 0
            eta = d.get('eta', 0) or 0
            
            self._send_message({
                'type': 'progress',
                'filename': filename,
                'progress': progress,
                'bytes': bytes_downloaded,
                'bytes_total': bytes_total,
                'eta': eta,
                'speed': speed
            })
        elif d['status'] == 'finished':
            self._send_message({
                'type': 'download_finished',
                'filename': filename
            })

    def _send_message(self, data):
        """Send JSON message to parent process"""
        try:
            print(json.dumps(data), flush=True)
        except:
            pass

    def debug(self, msg):
        """Debug logging"""
        pass  # Suppress debug messages

    def info(self, msg):
        """Info logging"""
        pass  # Suppress info messages

    def warning(self, msg):
        """Warning logging"""
        pass  # Suppress warnings

    def error(self, msg):
        """Error logging"""
        self._send_message({
            'type': 'error',
            'message': msg
        })

    def download(self):
        """Main download function"""
        if not self.url:
            self.error("No URL provided")
            return False
            
        try:
            # Set output directory
            self.ydl_opts['outtmpl'] = os.path.join(
                self.download_dir, 
                self.ydl_opts['outtmpl']
            )
            
            with yt_dlp.YoutubeDL(self.ydl_opts) as ydl:
                # Extract info first
                info = ydl.extract_info(self.url, download=False)
                
                if 'entries' in info:
                    # Playlist
                    entries = list(info['entries'])
                    total_count = len(entries)
                    
                    for i, entry in enumerate(entries, 1):
                        if entry:
                            title = entry.get('title', f'Video {i}')
                            self._send_message({
                                'type': 'download_start',
                                'playlist_index': i,
                                'playlist_count': total_count,
                                'title': title
                            })
                            
                            # Download single entry
                            ydl.download([entry['webpage_url']])
                else:
                    # Single video
                    title = info.get('title', 'Unknown')
                    self._send_message({
                        'type': 'download_start',
                        'playlist_index': 1,
                        'playlist_count': 1,
                        'title': title
                    })
                    
                    # Download
                    ydl.download([self.url])
                    
            return True
            
        except Exception as e:
            self.error(f"Download failed: {str(e)}")
            return False


def main():
    """Main entry point"""
    try:
        slave = NativeYoutubeDLSlave()
        success = slave.download()
        
        slave._send_message({
            'type': 'finished',
            'success': success
        })
        
        sys.exit(0 if success else 1)
        
    except Exception as e:
        print(json.dumps({
            'type': 'error',
            'message': f"Fatal error: {str(e)}"
        }), flush=True)
        sys.exit(1)


if __name__ == '__main__':
    main()
