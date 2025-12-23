I am building a Flutter app called "Bartleby." I have defined the requirements and tech stack in the file @BARTLEBY_CONTEXT.md.

Please analyze that context file.

Based on those requirements, please help me scaffold the initial project structure.

1. Generate the pubspec.yaml file with the dependencies listed in the context file.

2. Create the folder structure (e.g., lib/features, lib/shared, lib/core).

3. Write the main.dart file. It should set up the ProviderScope (for Riverpod) and initialize a basic MaterialApp with a dark/light theme toggle skeleton.

**Constraint**: Do not build the full editor logic yet. Just give me the skeleton so the app runs and shows a "Hello Bartleby" screen.

---

Now I need to implement the core Editor functionality.

Please verify the requirements in BARTLEBY_CONTEXT.md regarding the "Editor Engine" and help me write the following code:

1. State Management: Create a file lib/features/editor/providers/document_provider.dart. Define a Riverpod StateProvider (or NotifierProvider) to hold the current raw Markdown string.

2. The Editor UI: Create lib/features/editor/screens/editor_screen.dart. This should be a ConsumerWidget.

    - Layout: Use a responsive layout. On wide screens (Desktop), show a split view (Input on the left, Preview on the right). On narrow screens (Mobile/small Web), use a TabBar to toggle between "Edit" and "Preview".

    - Input Area: A multi-line TextField. Remove all borders (standard InputDecoration.collapsed) so it looks like a clean sheet of paper. Connect it to the Riverpod provider so changes update the state.

    - Preview Area: Use the flutter_markdown package to render the current state text.

3. Styling: Ensure the font for the Input is Fira Code (Monospace) and the Preview is Merriweather (Serif) via google_fonts, as per the context file.

Constraint: Do not implement File Open/Save yet. Just strictly the in-memory editing and previewing experience.

---

I need to implement File I/O, but maintaining the "Bartleby" minimalistic philosophy: No UI menus, only Keyboard Shortcuts.

Please refer to BARTLEBY_CONTEXT.md and help me implement the following:

1. The Logic Layer (lib/features/file_io/services/file_service.dart):

    - Create a service class to handle platform-specific logic:

        - Windows: Use dart:io and file_picker to read/write files to the disk.

        - Web: Use file_picker to import. For saving, since we can't easily overwrite files in the browser, implement a "Download" trigger (convert string to blob/anchor tag) that saves the current text as a .md file.

2. State Updates (document_provider.dart):

    - Update the existing provider to track the currentFilePath (String, nullable).

    - If currentFilePath is null, "Save" should trigger "Save As".

    - If currentFilePath exists (Windows only), "Save" should overwrite the file silently.

3. The Shortcut Wrapper:

    - Bind the following keys:

        - Ctrl+O: Trigger Open.

        - Ctrl+S: Trigger Save (or Save As if new).

        - Ctrl+Shift+S: Force "Save As".

*Constraint*: Ensure the shortcut logic detects the platform (macOS uses Command, Windows uses Control) so it feels native.

---

I need to add a Settings System so the user can customize the typography.

Please refer to BARTLEBY_CONTEXT.md (specifically the use of Riverpod and Google Fonts) and help me implement the following:

1. State Management & Persistence (lib/features/settings/providers/settings_provider.dart):

    - Create a StateNotifier (or Notifier) called SettingsNotifier that holds a SettingsState class.

    - Properties: editorFontSize (double), editorFontFamily (String), previewFontFamily (String).

    - Persistence: Use shared_preferences to load these values on startup and save them whenever they change.

    - Defaults: 16.0 size, 'Fira Code' for editor, 'Merriweather' for preview.

2. Curated Font List:

    - Define a separate const list of available fonts. Do not list all Google Fonts.

    - Mono options: Fira Code, JetBrains Mono, Roboto Mono, Source Code Pro.

    - Serif/Sans options: Merriweather, Roboto Slab, Lato, Open Sans.

3. The UI (lib/features/settings/widgets/settings_dialog.dart):

    - Create a clean, simple Dialog widget.

    - Include Dropdowns for Font Families and a Slider (or +/- buttons) for Font Size.

    - Updates should happen in real-time (user changes dropdown -> provider updates -> UI updates).

4. Integration:

    -Update editor_screen.dart to watch the settingsProvider. Apply the selected Google Font and size to the TextField and the Markdown Preview.

    - Add a keyboard shortcut Ctrl+, (Cmd+, on Mac) to open this SettingsDialog.

**Constraint**: Keep the code for the Settings Dialog simple. No complex tabs. Just a clean column of options.