"""
Native macOS Video Downloader Application
Using PyObjC/Cocoa for native macOS look and feel
"""

import os
import threading
from pathlib import Path

import objc
from Cocoa import *
from Foundation import *

# Import native download logic (GTK-free)
from downloader_native import Downloader
from WebKit import *


class DownloadHandler:
    """Handler to bridge native UI with existing download logic"""

    def __init__(self, ui_controller):
        self.ui_controller = ui_controller
        self.download_dir = str(Path.home() / "Downloads")
        self.prefer_mpeg = False
        self.automatic_subtitles = []
        self.url = ""
        self.mode = "audio"  # audio, video
        self.resolution = 1080

    def get_download_dir(self):
        return self.download_dir

    def get_prefer_mpeg(self):
        return self.prefer_mpeg

    def get_automatic_subtitles(self):
        return self.automatic_subtitles

    def get_url(self):
        return self.url

    def get_mode(self):
        return self.mode

    def get_resolution(self):
        return self.resolution

    def on_playlist_request(self):
        # Show dialog asking user if they want to download playlist
        return self.ui_controller.showPlaylistDialog()

    def on_login_request(self):
        # Show login dialog
        return self.ui_controller.showLoginDialog()

    def on_password_request(self):
        # Show password dialog
        return self.ui_controller.showPasswordDialog()

    def on_error(self, msg):
        # Show error in UI
        self.ui_controller.showError(msg)

    def on_progress(self, filename, progress, bytes_, bytes_total, eta, speed):
        # Update progress in UI
        self.ui_controller.updateProgress(filename, progress, bytes_, bytes_total, eta, speed)

    def on_download_start(self, playlist_index, playlist_count, title):
        # Update UI with download info
        self.ui_controller.downloadStarted(playlist_index, playlist_count, title)

    def on_download_lock(self, name):
        # Simple lock implementation for now
        return True

    def on_download_thumbnail(self, thumbnail):
        # Update thumbnail in UI
        self.ui_controller.updateThumbnail(thumbnail)

    def on_download_finished(self, filename):
        # Notify UI of completion
        self.ui_controller.downloadFinished(filename)

    def on_pulse(self):
        # Keep UI responsive
        pass

    def on_finished(self, success):
        # Download process finished
        self.ui_controller.downloadProcessFinished(success)


class VideoDownloaderMainWindow(NSWindowController):
    """Main window controller for the native macOS UI"""

    def initWithWindow_(self, window):
        self = objc.super(VideoDownloaderMainWindow, self).initWithWindow_(window)
        if self:
            self.setupUI()
            self.handler = DownloadHandler(self)
            self.downloader = None
        return self

    def setupUI(self):
        """Create the native macOS interface"""
        window = self.window()
        window.setTitle_("Video Downloader")
        window.setMinSize_(NSMakeSize(600, 400))

        # Create main content view
        content_view = NSView.alloc().initWithFrame_(NSMakeRect(0, 0, 600, 400))
        window.setContentView_(content_view)

        # URL input field
        self.url_field = NSTextField.alloc().initWithFrame_(NSMakeRect(20, 340, 460, 24))
        self.url_field.setPlaceholderString_("Enter video URL...")
        self.url_field.setTarget_(self)
        self.url_field.setAction_("urlChanged:")
        content_view.addSubview_(self.url_field)

        # Download button
        self.download_btn = NSButton.alloc().initWithFrame_(NSMakeRect(500, 340, 80, 24))
        self.download_btn.setTitle_("Download")
        self.download_btn.setBezelStyle_(NSBezelStyleRounded)
        self.download_btn.setTarget_(self)
        self.download_btn.setAction_("startDownload:")
        content_view.addSubview_(self.download_btn)

        # Mode selector (Audio/Video)
        self.mode_popup = NSPopUpButton.alloc().initWithFrame_(NSMakeRect(20, 300, 120, 24))
        self.mode_popup.addItemWithTitle_("Audio")
        self.mode_popup.addItemWithTitle_("Video")
        self.mode_popup.setTarget_(self)
        self.mode_popup.setAction_("modeChanged:")
        content_view.addSubview_(self.mode_popup)

        # Quality selector
        quality_label = NSTextField.alloc().initWithFrame_(NSMakeRect(160, 300, 60, 24))
        quality_label.setStringValue_("Quality:")
        quality_label.setBezeled_(False)
        quality_label.setDrawsBackground_(False)
        quality_label.setEditable_(False)
        content_view.addSubview_(quality_label)

        self.quality_popup = NSPopUpButton.alloc().initWithFrame_(NSMakeRect(220, 300, 100, 24))
        self.quality_popup.addItemWithTitle_("Best")
        self.quality_popup.addItemWithTitle_("1080p")
        self.quality_popup.addItemWithTitle_("720p")
        self.quality_popup.addItemWithTitle_("480p")
        content_view.addSubview_(self.quality_popup)

        # Download folder selection
        folder_label = NSTextField.alloc().initWithFrame_(NSMakeRect(20, 260, 100, 24))
        folder_label.setStringValue_("Download to:")
        folder_label.setBezeled_(False)
        folder_label.setDrawsBackground_(False)
        folder_label.setEditable_(False)
        content_view.addSubview_(folder_label)

        self.folder_field = NSTextField.alloc().initWithFrame_(NSMakeRect(120, 260, 360, 24))
        self.folder_field.setStringValue_(str(Path.home() / "Downloads"))
        self.folder_field.setEditable_(False)
        content_view.addSubview_(self.folder_field)

        self.folder_btn = NSButton.alloc().initWithFrame_(NSMakeRect(500, 260, 80, 24))
        self.folder_btn.setTitle_("Choose...")
        self.folder_btn.setBezelStyle_(NSBezelStyleRounded)
        self.folder_btn.setTarget_(self)
        self.folder_btn.setAction_("chooseFolder:")
        content_view.addSubview_(self.folder_btn)

        # Progress bar
        self.progress_bar = NSProgressIndicator.alloc().initWithFrame_(NSMakeRect(20, 220, 560, 12))
        self.progress_bar.setStyle_(NSProgressIndicatorStyleBar)
        self.progress_bar.setIndeterminate_(False)
        self.progress_bar.setMinValue_(0.0)
        self.progress_bar.setMaxValue_(100.0)
        content_view.addSubview_(self.progress_bar)

        # Status label
        self.status_label = NSTextField.alloc().initWithFrame_(NSMakeRect(20, 190, 560, 24))
        self.status_label.setStringValue_("Ready to download")
        self.status_label.setBezeled_(False)
        self.status_label.setDrawsBackground_(False)
        self.status_label.setEditable_(False)
        content_view.addSubview_(self.status_label)

        # WebKit preview (thumbnail/info)
        self.web_view = WKWebView.alloc().initWithFrame_(NSMakeRect(20, 20, 560, 160))
        self.web_view.loadHTMLString_baseURL_(
            "<html><body style='background:#f0f0f0;text-align:center;padding:50px;'>"
            "<h3>Video preview will appear here</h3></body></html>",
            None,
        )
        content_view.addSubview_(self.web_view)

    def urlChanged_(self, sender):
        """Handle URL field changes"""
        url = sender.stringValue()
        self.handler.url = url
        if url:
            self.updatePreview(url)

    def updatePreview(self, url):
        """Update WebKit preview with video info"""
        # Simple preview - in a real app you'd fetch video metadata
        html = f"""
        <html>
        <body style='font-family: -apple-system; padding: 20px; background: #f9f9f9;'>
            <h3>Video URL Detected</h3>
            <p><strong>URL:</strong> {url}</p>
            <p>Click Download to start processing...</p>
        </body>
        </html>
        """
        self.web_view.loadHTMLString_baseURL_(html, None)

    def modeChanged_(self, sender):
        """Handle mode popup changes"""
        selected = sender.indexOfSelectedItem()
        self.handler.mode = "audio" if selected == 0 else "video"

    def chooseFolder_(self, sender):
        """Handle folder selection"""
        panel = NSOpenPanel.openPanel()
        panel.setCanChooseDirectories_(True)
        panel.setCanChooseFiles_(False)
        panel.setAllowsMultipleSelection_(False)

        if panel.runModal() == NSModalResponseOK:
            url = panel.URLs()[0]
            path = url.path()
            self.folder_field.setStringValue_(path)
            self.handler.download_dir = path

    def startDownload_(self, sender):
        """Start the download process"""
        if not self.handler.url:
            self.showError("Please enter a video URL")
            return

        if self.downloader:
            # Cancel current download
            self.downloader.cancel()
            self.downloader = None
            self.download_btn.setTitle_("Download")
            self.status_label.setStringValue_("Download cancelled")
            return

        # Start new download
        self.download_btn.setTitle_("Cancel")
        self.status_label.setStringValue_("Starting download...")
        self.progress_bar.setDoubleValue_(0.0)

        # Create downloader in background thread
        def start_download():
            try:
                # Set environment variables for the downloader
                os.environ['DOWNLOAD_DIR'] = self.handler.download_dir
                os.environ['DOWNLOAD_MODE'] = self.handler.mode
                os.environ['DOWNLOAD_RESOLUTION'] = str(self.handler.resolution)
                os.environ['DOWNLOAD_URL'] = self.handler.url
                
                self.downloader = Downloader(self.handler)
                self.downloader.start()
            except Exception as e:
                self.performSelectorOnMainThread_withObject_waitUntilDone_(
                    "showError:", str(e), False
                )

        threading.Thread(target=start_download, daemon=True).start()

    def showError(self, message):
        """Show error dialog"""
        alert = NSAlert.alloc().init()
        alert.setMessageText_("Download Error")
        alert.setInformativeText_(message)
        alert.setAlertStyle_(NSAlertStyleWarning)
        alert.runModal()

        # Reset UI
        self.download_btn.setTitle_("Download")
        self.status_label.setStringValue_("Error: " + message)

    def updateProgress(self, filename, progress, bytes_, bytes_total, eta, speed):
        """Update download progress"""

        def update_ui():
            self.progress_bar.setDoubleValue_(progress * 100)
            speed_mb = speed / (1024 * 1024) if speed else 0
            self.status_label.setStringValue_(
                f"Downloading: {filename} ({progress:.1%}) - {speed_mb:.1f} MB/s"
            )

        self.performSelectorOnMainThread_withObject_waitUntilDone_(
            "performSelector:", objc.selector(update_ui), False
        )

    def downloadStarted(self, playlist_index, playlist_count, title):
        """Handle download start"""

        def update_ui():
            if playlist_count > 1:
                self.status_label.setStringValue_(
                    f"Downloading {playlist_index}/{playlist_count}: {title}"
                )
            else:
                self.status_label.setStringValue_(f"Downloading: {title}")

        self.performSelectorOnMainThread_withObject_waitUntilDone_(
            "performSelector:", objc.selector(update_ui), False
        )

    def downloadFinished(self, filename):
        """Handle download completion"""

        def update_ui():
            self.status_label.setStringValue_(f"Downloaded: {filename}")

        self.performSelectorOnMainThread_withObject_waitUntilDone_(
            "performSelector:", objc.selector(update_ui), False
        )

    def downloadProcessFinished(self, success):
        """Handle download process completion"""

        def update_ui():
            self.download_btn.setTitle_("Download")
            self.downloader = None
            if success:
                self.status_label.setStringValue_("Download completed successfully!")
                self.progress_bar.setDoubleValue_(100.0)
            else:
                self.status_label.setStringValue_("Download failed")
                self.progress_bar.setDoubleValue_(0.0)

        self.performSelectorOnMainThread_withObject_waitUntilDone_(
            "performSelector:", objc.selector(update_ui), False
        )

    def showPlaylistDialog(self):
        """Show playlist confirmation dialog"""
        alert = NSAlert.alloc().init()
        alert.setMessageText_("Playlist Detected")
        alert.setInformativeText_("This URL contains a playlist. Download all videos?")
        alert.addButtonWithTitle_("Download All")
        alert.addButtonWithTitle_("Download Single Video")

        response = alert.runModal()
        return response == NSAlertFirstButtonReturn

    def showLoginDialog(self):
        """Show login dialog (simplified)"""
        # For now, return empty credentials
        # In a full implementation, show a proper login dialog
        return ("", "")

    def showPasswordDialog(self):
        """Show password dialog (simplified)"""
        # For now, return empty password
        # In a full implementation, show a proper password dialog
        return ""

    def updateThumbnail(self, thumbnail_path):
        """Update thumbnail in preview"""
        if thumbnail_path and os.path.exists(thumbnail_path):
            html = f"""
            <html>
            <body style='font-family: -apple-system; padding: 20px; background: #f9f9f9; text-align: center;'>
                <img src='file://{thumbnail_path}' style='max-width: 100%; max-height: 120px; border-radius: 8px;'>
                <p>Downloading...</p>
            </body>
            </html>
            """
            self.web_view.loadHTMLString_baseURL_(html, None)


class VideoDownloaderApp(NSApplication):
    """Main application class"""

    def finishLaunching(self):
        """Application finished launching"""
        objc.super(VideoDownloaderApp, self).finishLaunching()

        # Create main window
        window = NSWindow.alloc().initWithContentRect_styleMask_backing_defer_(
            NSMakeRect(100, 100, 600, 400),
            NSWindowStyleMaskTitled
            | NSWindowStyleMaskClosable
            | NSWindowStyleMaskMiniaturizable
            | NSWindowStyleMaskResizable,
            NSBackingStoreBuffered,
            False,
        )

        # Create window controller
        self.main_window = VideoDownloaderMainWindow.alloc().initWithWindow_(window)
        window.center()
        window.makeKeyAndOrderFront_(None)

        # Set up menu bar
        self.setupMenuBar()

    def setupMenuBar(self):
        """Create native macOS menu bar"""
        main_menu = NSMenu.alloc().init()

        # App menu
        app_menu_item = NSMenuItem.alloc().init()
        app_menu = NSMenu.alloc().init()

        # About item
        about_item = NSMenuItem.alloc().initWithTitle_action_keyEquivalent_(
            "About Video Downloader", "orderFrontStandardAboutPanel:", ""
        )
        app_menu.addItem_(about_item)

        app_menu.addItem_(NSMenuItem.separatorItem())

        # Quit item
        quit_item = NSMenuItem.alloc().initWithTitle_action_keyEquivalent_(
            "Quit Video Downloader", "terminate:", "q"
        )
        app_menu.addItem_(quit_item)

        app_menu_item.setSubmenu_(app_menu)
        main_menu.addItem_(app_menu_item)

        # File menu
        file_menu_item = NSMenuItem.alloc().initWithTitle_action_keyEquivalent_("File", None, "")
        file_menu = NSMenu.alloc().initWithTitle_("File")

        new_item = NSMenuItem.alloc().initWithTitle_action_keyEquivalent_(
            "New Download", "newDownload:", "n"
        )
        file_menu.addItem_(new_item)

        file_menu_item.setSubmenu_(file_menu)
        main_menu.addItem_(file_menu_item)

        self.setMainMenu_(main_menu)

    def newDownload_(self, sender):
        """Handle new download menu item"""
        if hasattr(self, "main_window"):
            self.main_window.window().makeKeyAndOrderFront_(None)
