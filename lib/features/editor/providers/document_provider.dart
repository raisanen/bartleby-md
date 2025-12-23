import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Represents the current document state
class DocumentState {
  final String content;
  final bool isDirty;

  const DocumentState({
    this.content = '',
    this.isDirty = false,
  });

  DocumentState copyWith({
    String? content,
    bool? isDirty,
  }) {
    return DocumentState(
      content: content ?? this.content,
      isDirty: isDirty ?? this.isDirty,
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

  /// Clear the document
  void clear() {
    state = const DocumentState(content: '', isDirty: false);
  }

  /// Load new content (e.g., from a file)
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
