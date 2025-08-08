# Configuration Documentation

## ⚙️ Configuration Overview

Video Downloader uses GSettings for configuration management, providing both user-facing settings and hidden advanced options. All settings are automatically persisted and synchronized across application instances.

## 🎛️ User Settings

### Download Folder

**Key**: `download-folder`  
**Type**: `string`  
**Default**: `'xdg-download/VideoDownloader'`

Specifies the target directory for downloaded files.

```bash
# View current setting
gsettings get com.github.unrud.VideoDownloader download-folder

# Set custom folder
gsettings set com.github.unrud.VideoDownloader download-folder "/home/user/Videos"

# Reset to default
gsettings reset com.github.unrud.VideoDownloader download-folder
```

**Special Values**:
- `xdg-download/VideoDownloader`: Creates subfolder in user's Downloads directory
- Absolute paths: Direct folder specification
- Relative paths: Relative to user's home directory

### Download Mode

**Key**: `mode`  
**Type**: `string` (enum)  
**Default**: `'audio'`  
**Choices**: `'audio'`, `'video'`

Determines the default download mode when the application starts.

```bash
# Set to video mode
gsettings set com.github.unrud.VideoDownloader mode "video"

# Set to audio mode
gsettings set com.github.unrud.VideoDownloader mode "audio"
```

### Video Resolution

**Key**: `resolution`  
**Type**: `uint`  
**Default**: `1080`

Preferred video resolution for downloads. The application will select the closest available quality.

```bash
# Set preferred resolution
gsettings set com.github.unrud.VideoDownloader resolution 720
gsettings set com.github.unrud.VideoDownloader resolution 1440
gsettings set com.github.unrud.VideoDownloader resolution 65535  # Best quality
```

**Common Values**:
- `144`: 144p (lowest quality)
- `240`: 240p
- `360`: 360p
- `480`: 480p
- `720`: 720p HD
- `1080`: 1080p Full HD (default)
- `1440`: 1440p (2K)
- `2160`: 2160p (4K)
- `4320`: 4320p (8K)
- `65535`: Best available quality

### Format Preferences

**Key**: `prefer-mpeg`  
**Type**: `boolean`  
**Default**: `false`

When enabled, prioritizes MPEG-4/H.264 video codecs and AAC audio codecs for better compatibility.

```bash
# Enable MPEG preference
gsettings set com.github.unrud.VideoDownloader prefer-mpeg true

# Disable MPEG preference
gsettings set com.github.unrud.VideoDownloader prefer-mpeg false
```

### Automatic Subtitles

**Key**: `automatic-subtitles`  
**Type**: `array of strings`  
**Default**: `[]`

List of language codes for automatic subtitle downloads. The special value `"all"` downloads all available subtitles.

```bash
# Download English and German subtitles
gsettings set com.github.unrud.VideoDownloader automatic-subtitles "['en', 'de']"

# Download all available subtitles
gsettings set com.github.unrud.VideoDownloader automatic-subtitles "['all']"

# Disable automatic subtitles
gsettings set com.github.unrud.VideoDownloader automatic-subtitles "[]"
```

**Language Codes** (ISO 639-1):
- `en`: English
- `de`: German
- `fr`: French
- `es`: Spanish
- `ja`: Japanese
- `ko`: Korean
- `zh`: Chinese
- `ru`: Russian
- `ar`: Arabic
- `hi`: Hindi

## 🔧 Platform-Specific Configuration

### Flatpak Configuration

For Flatpak installations, use the `flatpak run --command=gsettings` wrapper:

```bash
# View all settings
flatpak run --command=gsettings com.github.unrud.VideoDownloader list-recursively com.github.unrud.VideoDownloader

# Set download folder
flatpak run --command=gsettings com.github.unrud.VideoDownloader set com.github.unrud.VideoDownloader download-folder "/home/user/Videos"

# Set automatic subtitles
flatpak run --command=gsettings com.github.unrud.VideoDownloader set com.github.unrud.VideoDownloader automatic-subtitles "['en','de']"
```

### Snap Configuration

For Snap installations, use the snap shell wrapper:

```bash
# Access gsettings within snap environment
snap run --shell video-downloader -c 'gsettings "$@"' '' list-recursively com.github.unrud.VideoDownloader

# Set automatic subtitles
snap run --shell video-downloader -c 'gsettings "$@"' '' set com.github.unrud.VideoDownloader automatic-subtitles "['de','en']"
```

## 📂 Configuration File Locations

### Native Installation
```
~/.config/glib-2.0/settings/keyfile
```

### Flatpak Installation
```
~/.var/app/com.github.unrud.VideoDownloader/config/glib-2.0/settings/keyfile
```

### Snap Installation
```
~/snap/video-downloader/current/.config/glib-2.0/settings/keyfile
```

## 🛠️ Advanced Configuration

### Schema Definition

The complete GSettings schema is defined in `data/com.github.unrud.VideoDownloader.gschema.xml`:

```xml
<schema id="com.github.unrud.VideoDownloader" path="/com/github/unrud/VideoDownloader/">
  <key type="s" name="download-folder">
    <default>'xdg-download/VideoDownloader'</default>
  </key>
  
  <key type="b" name="prefer-mpeg">
    <default>false</default>
  </key>
  
  <key type="as" name="automatic-subtitles">
    <default>[]</default>
  </key>
  
  <key type="s" name="mode">
    <choices>
      <choice value="audio"/>
      <choice value="video"/>
    </choices>
    <default>'audio'</default>
  </key>
  
  <key type="u" name="resolution">
    <default>1080</default>
  </key>
</schema>
```

### Environment Variables

#### Debug Configuration
```bash
# Enable yt-dlp debug output
G_MESSAGES_DEBUG=yt-dlp video-downloader

# Enable GObject reference debugging
G_MESSAGES_DEBUG=gobject-ref video-downloader

# Enable all debug output
G_MESSAGES_DEBUG=all video-downloader
```

#### Runtime Configuration
```bash
# Override settings schema directory (development)
GSETTINGS_SCHEMA_DIR=/path/to/schema video-downloader

# Force specific locale
LANGUAGE=de_DE video-downloader

# GTK theme override
GTK_THEME=Adwaita:dark video-downloader
```

## 🔄 Configuration Management

### Backup and Restore

#### Export Settings
```bash
# Export all settings
gsettings list-recursively com.github.unrud.VideoDownloader > video-downloader-settings.txt

# Export specific setting
gsettings get com.github.unrud.VideoDownloader download-folder > download-folder.txt
```

#### Import Settings
```bash
# Parse and restore from backup
while read line; do
  gsettings set $line
done < video-downloader-settings.txt
```

### Reset Configuration

#### Reset All Settings
```bash
# Reset all keys to defaults
gsettings reset-recursively com.github.unrud.VideoDownloader
```

#### Reset Specific Settings
```bash
# Reset individual keys
gsettings reset com.github.unrud.VideoDownloader download-folder
gsettings reset com.github.unrud.VideoDownloader automatic-subtitles
```

### Configuration Monitoring

#### Watch for Changes
```bash
# Monitor setting changes
gsettings monitor com.github.unrud.VideoDownloader

# Monitor specific key
gsettings monitor com.github.unrud.VideoDownloader download-folder
```

## 🎨 UI Integration

### Settings Binding

The application automatically binds UI controls to settings:

```python
# Property binding examples from the code
self.settings.bind('download-folder', model, 'download-folder',
                   Gio.SettingsBindFlags.DEFAULT)

self.settings.bind('mode', model, 'mode', 
                   Gio.SettingsBindFlags.DEFAULT)

self.settings.bind('resolution', model, 'resolution',
                   Gio.SettingsBindFlags.SET)
```

### Settings Access

The settings can be accessed through the hamburger menu:
- **Change Download Location**: Direct folder selection
- Application remembers the last used mode (audio/video)
- Resolution setting persists between sessions

## 🛡️ Security Considerations

### Sandboxing Impact

#### Flatpak Restrictions
- Download folder must be within allowed filesystem access
- Cannot access arbitrary system directories
- Settings are isolated per application

#### Permission Requirements
```json
// Flatpak manifest permissions
"--filesystem=xdg-download/VideoDownloader:create"  // Download folder access
"--filesystem=home:ro"                              // Read-only home access (if needed)
```

### Safe Defaults

- Default download folder is within user's Downloads directory
- No automatic execution of downloaded files
- Subtitle downloads are opt-in
- Network access is limited to download operations

This configuration system provides flexible customization while maintaining security and user-friendly defaults.
