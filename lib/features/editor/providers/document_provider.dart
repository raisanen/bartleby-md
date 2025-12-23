import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the current document state
class DocumentState {
  final String content;
  final bool isDirty;
  final String? filePath;
  final String? fileName;

  const DocumentState({
    this.content = '',
    this.isDirty = false,
    this.filePath,
    this.fileName,
  });

  /// Whether this is a new unsaved document
  bool get isNewDocument => filePath == null;

  /// Display name for the document (filename or "Untitled")
  String get displayName => fileName ?? 'Untitled';

  /// Title with dirty indicator
  String get windowTitle {
    final name = displayName;
    return isDirty ? '$name •' : name;
  }

  DocumentState copyWith({
    String? content,
    bool? isDirty,
    String? filePath,
    String? fileName,
    bool clearFilePath = false,
  }) {
    return DocumentState(
      content: content ?? this.content,
      isDirty: isDirty ?? this.isDirty,
      filePath: clearFilePath ? null : (filePath ?? this.filePath),
      fileName: clearFilePath ? null : (fileName ?? this.fileName),
    );
  }
}

/// Notifier that manages the document state
class DocumentNotifier extends StateNotifier<DocumentState> {
  DocumentNotifier() : super(const DocumentState(content: _defaultContent));

  /// Default content to show when app starts
  static const String _defaultContent = '''# Welcome to Bartleby

A minimalist Markdown editor that *prefers not to* bloat.

## Features

- **Clean**, distraction-free writing
- Live preview with split view
- Dark and light themes

> "I would prefer not to."
> — Bartleby, the Scrivener

Start typing to begin your document...
''';

  /// Update the document content
  void updateContent(String newContent) {
    state = state.copyWith(
      content: newContent,
      isDirty: true,
    );
  }

  /// Reset the dirty flag (e.g., after saving)
  void markClean() {
    state = state.copyWith(isDirty: false);
  }

  /// Set the file path after saving
  void setFilePath(String filePath) {
    // Extract filename from path
    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    state = state.copyWith(
      filePath: filePath,
      fileName: fileName,
      isDirty: false,
    );
  }

  /// Create a new document
  void newDocument() {
    state = const DocumentState(content: '', isDirty: false);
  }

  /// Load content from a file
  void loadFromFile(String content, String filePath) {
    final fileName = filePath.split(RegExp(r'[/\\]')).last;
    state = DocumentState(
      content: content,
      isDirty: false,
      filePath: filePath,
      fileName: fileName,
    );
  }

  /// Clear the document (legacy method for compatibility)
  void clear() {
    newDocument();
  }

  /// Load new content (legacy method for compatibility)
  void loadContent(String content) {
    state = DocumentState(content: content, isDirty: false);
  }
}

/// Provider for the document state
final documentProvider = StateNotifierProvider<DocumentNotifier, DocumentState>(
  (ref) => DocumentNotifier(),
);

/// Convenience provider to get just the content string
final documentContentProvider = Provider<String>((ref) {
  return ref.watch(documentProvider).content;
});
