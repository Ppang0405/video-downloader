# UI Design Documentation

## 🎨 Design Philosophy

Video Downloader follows the GNOME Human Interface Guidelines (HIG) and leverages Libadwaita to provide a modern, accessible, and intuitive user experience that feels native to GNOME desktop environments.

## 🏗️ UI Architecture

### Technology Stack

#### Core Technologies
- **GTK 4**: Modern toolkit with hardware acceleration
- **Libadwaita**: GNOME design system implementation
- **GObject Introspection**: Python bindings for GTK
- **Template System**: UI definitions in XML

#### Design Principles
- **Adaptive Design**: Responsive to different window sizes
- **Accessibility First**: Screen reader and keyboard navigation support
- **Visual Hierarchy**: Clear information architecture
- **Progressive Disclosure**: Advanced features hidden until needed

## 📱 Layout Structure

### Application Window Hierarchy

```mermaid
graph TD
    AppWindow[AdwApplicationWindow]
    Header[AdwHeaderBar]
    Stack[AdwViewStack]
    
    AppWindow --> Header
    AppWindow --> Stack
    
    Stack --> StartPage[Start Page]
    Stack --> DownloadPage[Download Page] 
    Stack --> SuccessPage[Success Page]
    Stack --> ErrorPage[Error Page]
    
    StartPage --> ModeStack[Audio/Video Stack]
    ModeStack --> AudioPage[Audio Mode]
    ModeStack --> VideoPage[Video Mode]
    
    DownloadPage --> Progress[Progress UI]
    DownloadPage --> Thumbnails[Thumbnail Carousel]
```

### State-Based Navigation

```mermaid
stateDiagram-v2
    [*] --> start : Application Launch
    start --> download : URL Submitted
    download --> success : Download Complete
    download --> error : Download Failed
    download --> start : User Cancels
    success --> start : Back Button
    error --> start : Back Button
    
    note right of start
        Audio/Video Mode Toggle
        URL Input Field
        Download Button
    end note
    
    note right of download
        Progress Bar
        Thumbnail Carousel
        Cancel Button
    end note
```

## 🎯 Key UI Components

### 1. Header Bar (`AdwHeaderBar`)

#### Structure
```xml
<object class="AdwHeaderBar">
  <property name="title-widget">
    <object class="AdwWindowTitle">
      <property name="title" translatable="yes">Video Downloader</property>
    </object>
  </property>
  <child type="end">
    <object class="GtkMenuButton">
      <property name="icon-name">open-menu-symbolic</property>
      <property name="popover">hamburger_popover_menu</property>
    </object>
  </child>
</object>
```

#### Features
- **Application Title**: Dynamic title updates based on state
- **Hamburger Menu**: Access to settings and actions
- **Minimal Design**: Clean, distraction-free interface

### 2. Mode Selection (`AdwViewStack`)

#### Audio Mode Interface
```xml
<object class="AdwPreferencesPage">
  <child>
    <object class="AdwPreferencesGroup">
      <child>
        <object class="AdwEntryRow" id="audio_url_wdg">
          <property name="title" translatable="yes">URL</property>
          <property name="activates-default">True</property>
        </object>
      </child>
      <child>
        <object class="AdwActionRow">
          <property name="title" translatable="yes">Format</property>
          <property name="subtitle" translatable="yes">MP3</property>
        </object>
      </child>
    </object>
  </child>
</object>
```

#### Video Mode Interface
```xml
<object class="AdwPreferencesPage">
  <child>
    <object class="AdwPreferencesGroup">
      <child>
        <object class="AdwEntryRow" id="video_url_wdg">
          <property name="title" translatable="yes">URL</property>
        </object>
      </child>
      <child>
        <object class="AdwComboRow" id="resolution_wdg">
          <property name="title" translatable="yes">Quality</property>
          <property name="model">
            <object class="GtkStringList"/>
          </property>
        </object>
      </child>
      <child>
        <object class="AdwSwitchRow" id="prefer_mpeg_wdg">
          <property name="title" translatable="yes">Prefer MP4</property>
        </object>
      </child>
    </object>
  </child>
</object>
```

### 3. Download Progress Interface

#### Progress Visualization
```xml
<object class="GtkBox">
  <property name="orientation">vertical</property>
  <child>
    <object class="AdwCarousel" id="download_images_wdg">
      <property name="allow-mouse-drag">False</property>
      <property name="allow-scroll-wheel">False</property>
      <property name="allow-long-swipes">False</property>
    </object>
  </child>
  <child>
    <object class="GtkProgressBar" id="download_progress_wdg">
      <property name="show-text">False</property>
    </object>
  </child>
  <child>
    <object class="GtkLabel" id="download_title_wdg">
      <property name="wrap">True</property>
      <property name="ellipsize">end</property>
    </object>
  </child>
</object>
```

#### Real-time Updates
- **Progress Bar**: Visual download completion percentage
- **Speed/ETA Display**: Network transfer information
- **Thumbnail Carousel**: Video preview images
- **Title Display**: Current download title

## 🎨 Visual Design System

### Color Palette

#### Adaptive Colors
```css
/* Colors adapt to light/dark theme automatically */
@define-color accent_color #3584e4;       /* Blue accent */
@define-color destructive_color #e01b24;  /* Red for errors */
@define-color success_color #2ec27e;      /* Green for success */
@define-color warning_color #f5c211;      /* Yellow for warnings */
```

#### Theme Integration
- **Light Theme**: High contrast, clean appearance
- **Dark Theme**: Reduced eye strain, OLED-friendly
- **High Contrast**: Enhanced accessibility
- **Automatic**: Follows system theme preference

### Typography

#### Text Hierarchy
```css
/* Libadwaita text styles */
.title-1 { font-size: 20pt; font-weight: 800; }
.title-2 { font-size: 17pt; font-weight: 800; }
.title-3 { font-size: 15pt; font-weight: 700; }
.title-4 { font-size: 13pt; font-weight: 700; }
.heading { font-size: 11pt; font-weight: 700; }
.body { font-size: 11pt; font-weight: 400; }
.caption { font-size: 9pt; font-weight: 400; }
```

#### Text Usage
- **Window Title**: .title-4 style
- **Page Headers**: .title-3 style  
- **Section Labels**: .heading style
- **Body Text**: .body style
- **Secondary Info**: .caption style

### Spacing and Layout

#### Consistent Spacing
```css
/* Standard spacing units */
--space-6: 6px;   /* Minimal spacing */
--space-12: 12px; /* Small spacing */
--space-18: 18px; /* Medium spacing */
--space-24: 24px; /* Large spacing */
--space-36: 36px; /* Extra large spacing */
```

#### Layout Principles
- **12px Grid**: All measurements aligned to grid
- **Consistent Margins**: Standard spacing between elements  
- **Breathing Room**: Adequate whitespace for readability
- **Content Width**: Optimal line length for text

## 🎛️ Interactive Elements

### Input Controls

#### URL Entry Fields
```python
# AdwEntryRow with validation
self.audio_url_wdg.connect('changed', self._on_url_changed)
self.audio_url_wdg.set_property('activates-default', True)
```

#### Quality Selection
```python
# AdwComboRow with dynamic options
for description in self.model.resolutions.values():
    self.resolution_wdg.get_model().append(description)
```

#### Boolean Options
```python
# AdwSwitchRow for preferences
PropertyBinding(
    self.model, 'prefer-mpeg', 
    self.prefer_mpeg_wdg, 'active', bi=True
)
```

### Action Controls

#### Primary Actions
```xml
<!-- Download button with suggested action style -->
<object class="GtkButton" id="audio_download_wdg">
  <property name="label" translatable="yes">Download</property>
  <property name="action-name">win.download</property>
  <style>
    <class name="suggested-action"/>
  </style>
</object>
```

#### Secondary Actions
```xml
<!-- Cancel button with destructive style -->
<object class="GtkButton" id="download_cancel_wdg">
  <property name="label" translatable="yes">Cancel</property>
  <property name="action-name">win.cancel</property>
  <style>
    <class name="destructive-action"/>
  </style>
</object>
```

## 📱 Responsive Design

### Adaptive Layouts

#### Window Size Adaptation
```python
# Responsive to different window sizes
def _update_layout_for_size(self, width, height):
    if width < 500:
        # Compact layout for narrow windows
        self.set_narrow_mode(True)
    else:
        # Full layout for wider windows  
        self.set_narrow_mode(False)
```

#### Content Scaling
- **Text Scaling**: Respects system font size preferences
- **Touch Targets**: Minimum 44px touch targets for accessibility
- **Icon Scaling**: Vector icons scale without quality loss

### Breakpoint Behavior

#### Mobile-Friendly Design
- **Single Column**: Linear layout for narrow screens
- **Touch-Friendly**: Larger interactive elements
- **Gesture Support**: Swipe navigation where appropriate

## ♿ Accessibility Features

### Keyboard Navigation

#### Focus Management
```python
def _update_focus_and_default(self):
    state = self.main_stack_wdg.get_visible_child_name()
    if state == 'start':
        if mode == 'audio':
            self.audio_url_wdg.grab_focus()
        elif mode == 'video':
            self.video_url_wdg.grab_focus()
```

#### Keyboard Shortcuts
```xml
<object class="GtkShortcutController">
  <child>
    <object class="GtkShortcut">
      <property name="trigger">Ctrl+n</property>
      <property name="action">action(app.new-window)</property>
    </object>
  </child>
</object>
```

### Screen Reader Support

#### Semantic Markup
```xml
<!-- Proper labeling for screen readers -->
<object class="AdwEntryRow">
  <property name="title" translatable="yes">Video URL</property>
  <accessibility>
    <property name="label" translatable="yes">Enter video URL to download</property>
  </accessibility>
</object>
```

#### ARIA Attributes
- **Role Definitions**: Proper widget roles
- **State Announcements**: Progress and status updates
- **Error Messages**: Clear error communication

### High Contrast Support

#### Color Independence
- **Symbolic Icons**: Scale and recolor appropriately
- **Border Emphasis**: Clear element boundaries
- **Pattern Usage**: Not relying solely on color for meaning

## 🎭 Animation and Feedback

### Visual Transitions

#### State Transitions
```python
# Smooth transitions between UI states
self.main_stack_wdg.set_transition_type(Gtk.StackTransitionType.SLIDE_LEFT_RIGHT)
self.main_stack_wdg.set_transition_duration(250)
```

#### Progress Animation
```python
# Smooth progress bar animation
if progress < 0:
    self.download_progress_wdg.pulse()  # Indeterminate progress
else:
    self.download_progress_wdg.set_fraction(progress)  # Determinate progress
```

### User Feedback

#### Status Communication
- **Toast Messages**: Non-intrusive notifications
- **Progress Indicators**: Clear operation status
- **Error States**: Informative error messages
- **Success Confirmation**: Clear completion indication

#### Loading States
```python
# Show loading state during operations
self.download_progress_wdg.set_fraction(-1)  # Indeterminate
self.download_title_wdg.set_text('…')        # Loading placeholder
```

## 🔧 Customization and Theming

### CSS Theming

#### Custom Styles
```css
/* Application-specific styling */
.download-progress {
    min-height: 6px;
    border-radius: 3px;
}

.thumbnail-carousel {
    border-radius: 12px;
    background: alpha(@view_bg_color, 0.5);
}
```

#### Theme Variables
```css
/* Using Libadwaita color palette */
.success-message {
    color: @success_color;
}

.error-message {
    color: @error_color;
}
```

### Icon System

#### Symbolic Icons
- **Scalable**: Vector-based for all resolutions
- **Themeable**: Adapt to user's icon theme
- **Consistent**: Following system icon guidelines

```xml
<object class="GtkImage">
  <property name="icon-name">video-x-generic-symbolic</property>
  <property name="pixel-size">64</property>
</object>
```

This UI design creates an intuitive, accessible, and visually appealing interface that seamlessly integrates with the GNOME desktop environment while providing excellent usability across different devices and accessibility needs.
