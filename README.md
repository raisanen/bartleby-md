# Bartleby

> *"I would prefer not to."*

A minimalist Markdown editor that prefers not to bloat.

## Philosophy

Bartleby embraces the "Prefer Not To" philosophy:
- **No complex toolbars** — keyboard shortcuts only
- **No proprietary formats** — plain Markdown files
- **No accounts** — your files, your system
- **No distractions** — 95% of the UI is the text editor

## Features

### Editor
- Clean, distraction-free writing environment
- Live Markdown preview (split view on desktop, tabs on mobile)
- Resizable preview pane with drag handle
- Current line highlighting in both editor and preview
- Synchronized scrolling between editor and preview
- Customizable typography (fonts and sizes)

### Settings (`Ctrl+,`)
- **Editor Font**: Fira Code, JetBrains Mono, Roboto Mono, Source Code Pro
- **Preview Font**: Merriweather, Roboto Slab, Lato, Open Sans
- **Font Size**: Adjustable (10-32px)
- Settings persist across sessions

### Themes
- **Bartleby Light** — Clean, minimal light theme
- **Scrivener Dark** — Writer-friendly dark theme

### File Operations
- **Windows**: Native Open/Save/Save As dialogs
- **Web**: Import/Export (download) flow

### Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| `Ctrl+N` | New document |
| `Ctrl+O` | Open file |
| `Ctrl+S` | Save |
| `Ctrl+Shift+S` | Save As |
| `Ctrl+B` | **Bold** |
| `Ctrl+I` | *Italic* |
| `Ctrl+Alt+S` | ~~Strikethrough~~ |
| `Ctrl+`` ` `` | `Inline code` |
| `Ctrl+K` | Insert link |
| `Ctrl+1` to `Ctrl+6` | Headings |
| `Ctrl+Shift+P` | Toggle preview |
| `Ctrl+,` | Settings |

*Right-click for context menu with all options.*

## Tech Stack

- **Framework**: Flutter
- **State Management**: Riverpod
- **Typography**: Google Fonts (Fira Code, Merriweather)
- **Markdown**: flutter_markdown

## Target Platforms

- Windows (Desktop)
- Web (PWA)

## Getting Started

```bash
# Install dependencies
flutter pub get
```

```bash
# Run on Windows
flutter run -d windows
```

```bash
# Run on Web
flutter run -d chrome
```

## License

MIT
