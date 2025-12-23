# BARTLEBY_CONTEXT.md
## Project Identity
**Name:** Bartleby
**Type:** Minimalist Markdown Editor
**Target Platforms:** Windows (Desktop), Web (PWA)
**Core Philosophy:** "Prefer Not To." Avoid bloat. No complex toolbars, no proprietary formats, no accounts.
**Aesthetic:** Clean, distraction-free, "Zen" mode. 95% of the UI is the text editor.

## Tech Stack
* **Framework:** Flutter (Latest Stable)
* **Language:** Dart
* **State Management:** Flutter Riverpod (for document state and settings)
* **Typography:** Google Fonts (Fira Code for editor, Merriweather for reading)
* **Icons:** Lucide or Phosphor (via Flutter packages) if strictly necessary; otherwise standard Material/Cupertino.

## Key Dependencies
* `flutter_markdown`: For rendering the preview.
* `file_picker`: For opening/saving local files.
* `path_provider`: For directory access.
* `shared_preferences`: For saving user settings (theme, font size).
* `google_fonts`: For typography.
* `window_manager`: For custom minimalistic title bar on Windows.

## Functional Requirements (MVP)
1.  **Editor Engine:**
    * Plain text input with syntax highlighting (basic coloring for # Headers, *bold*, > quotes).
    * Live Preview toggle (or split view).
2.  **File Operations:**
    * Windows: Native Open/Save/Save As flow.
    * Web: Upload (Import) / Download (Export) flow.
3.  **UI/UX:**
    * Typewriter Scrolling (Active line stays centered).
    * Focus Mode (Fade out UI elements when typing).
    * Theme Toggle (Bartleby Light / Scrivener Dark).

## Coding Standards
* **Architecture:** Feature-first folder structure (e.g., `lib/features/editor`, `lib/features/settings`).
* **Style:** Use strictly typed Dart. Avoid `dynamic` unless absolutely necessary.
* **Comments:** Comment complex logic, but prefer self-documenting variable names.
* **Widgets:** Extract standard widgets (buttons, text fields) to `lib/shared/widgets`.