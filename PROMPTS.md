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

