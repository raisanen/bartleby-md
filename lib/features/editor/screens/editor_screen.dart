import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../file_io/providers/file_operations_provider.dart';
import '../providers/document_provider.dart';
import '../widgets/line_highlight_controller.dart';

/// Intent for toggling the preview pane
class _TogglePreviewIntent extends Intent {
  const _TogglePreviewIntent();
}

/// Intent for bold formatting (Ctrl+B)
class _BoldIntent extends Intent {
  const _BoldIntent();
}

/// Intent for italic formatting (Ctrl+I)
class _ItalicIntent extends Intent {
  const _ItalicIntent();
}

/// Intent for strikethrough formatting (Ctrl+Shift+S)
class _StrikethroughIntent extends Intent {
  const _StrikethroughIntent();
}

/// Intent for inline code formatting (Ctrl+`)
class _InlineCodeIntent extends Intent {
  const _InlineCodeIntent();
}

/// Intent for link insertion (Ctrl+K)
class _LinkIntent extends Intent {
  const _LinkIntent();
}

/// Intent for heading (Ctrl+1 through Ctrl+6)
class _HeadingIntent extends Intent {
  final int level;
  const _HeadingIntent(this.level);
}

/// Intent for opening a file (Ctrl+O)
class _OpenFileIntent extends Intent {
  const _OpenFileIntent();
}

/// Intent for saving a file (Ctrl+S)
class _SaveFileIntent extends Intent {
  const _SaveFileIntent();
}

/// Intent for Save As (Ctrl+Shift+S on non-strikethrough context)
class _SaveAsIntent extends Intent {
  const _SaveAsIntent();
}

/// Intent for new document (Ctrl+N)
class _NewDocumentIntent extends Intent {
  const _NewDocumentIntent();
}

/// The main editor screen with responsive split/tab layout
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen>
    with SingleTickerProviderStateMixin {
  late final LineHighlightController _textController;
  late final TabController _tabController;
  late final ScrollController _editorScrollController;
  late final ScrollController _previewScrollController;

  /// Flag to prevent infinite scroll sync loops
  bool _isSyncingScroll = false;

  /// Breakpoint for switching between split view and tab view
  static const double _splitViewBreakpoint = 800.0;

  /// Minimum width for each pane
  static const double _minPaneWidth = 200.0;

  /// Split ratio (0.0 to 1.0) - represents editor width proportion
  double _splitRatio = 0.5;

  /// Whether the preview pane is collapsed
  bool _isPreviewCollapsed = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);

    // Initialize scroll controllers for synchronized scrolling
    _editorScrollController = ScrollController();
    _previewScrollController = ScrollController();
    _editorScrollController.addListener(_onEditorScroll);
    _previewScrollController.addListener(_onPreviewScroll);

    // Initialize controller with current document content
    // Colors will be updated in didChangeDependencies when context is available
    final initialContent = ref.read(documentProvider).content;
    _textController = LineHighlightController(
      text: initialContent,
      activeLineColor: Colors.white, // Placeholder, updated in didChangeDependencies
      inactiveLineColor: Colors.grey,
      baseStyle: const TextStyle(fontSize: 15),
    );

    // Listen to selection changes to update highlighting
    _textController.addListener(_onSelectionChanged);
  }

  /// Sync preview scroll when editor scrolls
  void _onEditorScroll() {
    if (_isSyncingScroll) return;
    if (!_editorScrollController.hasClients || !_previewScrollController.hasClients) return;

    final editorMax = _editorScrollController.position.maxScrollExtent;
    if (editorMax <= 0) return;

    final scrollRatio = _editorScrollController.offset / editorMax;
    final previewMax = _previewScrollController.position.maxScrollExtent;
    final targetOffset = (scrollRatio * previewMax).clamp(0.0, previewMax);

    _isSyncingScroll = true;
    _previewScrollController.jumpTo(targetOffset);
    _isSyncingScroll = false;
  }

  /// Sync editor scroll when preview scrolls
  void _onPreviewScroll() {
    if (_isSyncingScroll) return;
    if (!_editorScrollController.hasClients || !_previewScrollController.hasClients) return;

    final previewMax = _previewScrollController.position.maxScrollExtent;
    if (previewMax <= 0) return;

    final scrollRatio = _previewScrollController.offset / previewMax;
    final editorMax = _editorScrollController.position.maxScrollExtent;
    final targetOffset = (scrollRatio * editorMax).clamp(0.0, editorMax);

    _isSyncingScroll = true;
    _editorScrollController.jumpTo(targetOffset);
    _isSyncingScroll = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateControllerColors();
  }

  /// Updates the controller colors based on current theme
  void _updateControllerColors() {
    final colorScheme = Theme.of(context).colorScheme;
    final baseStyle = GoogleFonts.firaCode(
      fontSize: 15,
      height: 1.6,
    );

    _textController.updateColors(
      activeLineColor: colorScheme.onSurface,
      inactiveLineColor: colorScheme.onSurface.withOpacity(0.5),
    );
    _textController.updateStyle(baseStyle);
  }

  /// Called when selection changes to trigger re-highlight
  void _onSelectionChanged() {
    // The controller's buildTextSpan will be called automatically
    // when the TextField rebuilds, but we need to ensure it happens
    // by marking the widget as needing a rebuild
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _textController.removeListener(_onSelectionChanged);
    _textController.dispose();
    _tabController.dispose();
    _editorScrollController.removeListener(_onEditorScroll);
    _previewScrollController.removeListener(_onPreviewScroll);
    _editorScrollController.dispose();
    _previewScrollController.dispose();
    super.dispose();
  }

  void _onTextChanged(String value) {
    ref.read(documentProvider.notifier).updateContent(value);
  }

  /// Toggle the preview pane visibility
  void _togglePreview() {
    setState(() {
      _isPreviewCollapsed = !_isPreviewCollapsed;
    });
  }

  // ============================================
  // File Operations
  // ============================================

  /// Creates a new empty document
  Future<void> _newDocument() async {
    final docState = ref.read(documentProvider);

    // If current document is dirty, we could show a confirmation dialog
    // For now, in Bartleby spirit, we just create a new document
    if (docState.isDirty) {
      // TODO: Consider adding a confirmation dialog
    }

    ref.read(fileOperationsProvider.notifier).newDocument();
  }

  /// Opens a file
  Future<void> _openFile() async {
    await ref.read(fileOperationsProvider.notifier).openFile();
  }

  /// Saves the current file (or triggers Save As if new)
  Future<void> _saveFile() async {
    await ref.read(fileOperationsProvider.notifier).save();
  }

  /// Forces a Save As dialog
  Future<void> _saveFileAs() async {
    await ref.read(fileOperationsProvider.notifier).saveAs();
  }

  // ============================================
  // Formatting Operations
  // ============================================

  /// Wraps selected text with markdown syntax, or inserts at cursor
  void _wrapSelection(String prefix, [String? suffix]) {
    suffix ??= prefix;
    final text = _textController.text;
    final selection = _textController.selection;

    if (!selection.isValid) return;

    final selectedText = selection.textInside(text);
    final beforeSelection = text.substring(0, selection.start);
    final afterSelection = text.substring(selection.end);

    String newText;
    int newCursorPos;

    if (selectedText.isEmpty) {
      // No selection - insert syntax and place cursor in the middle
      newText = '$beforeSelection$prefix$suffix$afterSelection';
      newCursorPos = selection.start + prefix.length;
    } else {
      // Wrap selected text
      newText = '$beforeSelection$prefix$selectedText$suffix$afterSelection';
      newCursorPos = selection.start + prefix.length + selectedText.length + suffix.length;
    }

    _textController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorPos),
    );
    _onTextChanged(newText);
  }

  /// Inserts or toggles a heading at the current line
  void _insertHeading(int level) {
    final text = _textController.text;
    final selection = _textController.selection;

    if (!selection.isValid) return;

    // Find the start of the current line
    int lineStart = selection.start;
    while (lineStart > 0 && text[lineStart - 1] != '\n') {
      lineStart--;
    }

    // Find the end of the current line
    int lineEnd = selection.start;
    while (lineEnd < text.length && text[lineEnd] != '\n') {
      lineEnd++;
    }

    final currentLine = text.substring(lineStart, lineEnd);
    final headingPrefix = '${'#' * level} ';

    String newLine;
    // Check if line already has a heading prefix
    final headingMatch = RegExp(r'^#{1,6}\s').firstMatch(currentLine);
    if (headingMatch != null) {
      // Replace existing heading
      newLine = headingPrefix + currentLine.substring(headingMatch.end);
    } else {
      // Add heading prefix
      newLine = headingPrefix + currentLine;
    }

    final beforeLine = text.substring(0, lineStart);
    final afterLine = text.substring(lineEnd);
    final newText = '$beforeLine$newLine$afterLine';
    final newCursorPos = lineStart + headingPrefix.length;

    _textController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorPos),
    );
    _onTextChanged(newText);
  }

  /// Inserts a link template
  void _insertLink() {
    final text = _textController.text;
    final selection = _textController.selection;

    if (!selection.isValid) return;

    final selectedText = selection.textInside(text);
    final beforeSelection = text.substring(0, selection.start);
    final afterSelection = text.substring(selection.end);

    String newText;
    int newCursorPos;

    if (selectedText.isEmpty) {
      // No selection - insert link template with cursor in text area
      newText = '$beforeSelection[](url)$afterSelection';
      newCursorPos = selection.start + 1; // Position after [
    } else {
      // Use selected text as link text
      newText = '$beforeSelection[$selectedText](url)$afterSelection';
      newCursorPos = selection.start + selectedText.length + 3; // Position after (
    }

    _textController.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newCursorPos),
    );
    _onTextChanged(newText);
  }

  @override
  Widget build(BuildContext context) {
    // Watch the document state to sync if loaded externally
    final documentState = ref.watch(documentProvider);

    // Sync controller if content changed externally (e.g., file load)
    if (_textController.text != documentState.content) {
      _textController.text = documentState.content;
      _textController.selection = TextSelection.collapsed(
        offset: documentState.content.length,
      );
    }

    // Wrap with keyboard shortcuts
    return Shortcuts(
      shortcuts: <ShortcutActivator, Intent>{
        // Ctrl+Shift+P to toggle preview
        const SingleActivator(
          LogicalKeyboardKey.keyP,
          control: true,
          shift: true,
        ): const _TogglePreviewIntent(),
        // Ctrl+B for bold
        const SingleActivator(
          LogicalKeyboardKey.keyB,
          control: true,
        ): const _BoldIntent(),
        // Ctrl+I for italic
        const SingleActivator(
          LogicalKeyboardKey.keyI,
          control: true,
        ): const _ItalicIntent(),
        // Ctrl+Alt+S for strikethrough (changed from Ctrl+Shift+S for file save)
        const SingleActivator(
          LogicalKeyboardKey.keyS,
          control: true,
          alt: true,
        ): const _StrikethroughIntent(),
        // Ctrl+` for inline code
        const SingleActivator(
          LogicalKeyboardKey.backquote,
          control: true,
        ): const _InlineCodeIntent(),
        // Ctrl+K for link
        const SingleActivator(
          LogicalKeyboardKey.keyK,
          control: true,
        ): const _LinkIntent(),
        // Ctrl+1 through Ctrl+6 for headings
        const SingleActivator(
          LogicalKeyboardKey.digit1,
          control: true,
        ): const _HeadingIntent(1),
        const SingleActivator(
          LogicalKeyboardKey.digit2,
          control: true,
        ): const _HeadingIntent(2),
        const SingleActivator(
          LogicalKeyboardKey.digit3,
          control: true,
        ): const _HeadingIntent(3),
        const SingleActivator(
          LogicalKeyboardKey.digit4,
          control: true,
        ): const _HeadingIntent(4),
        const SingleActivator(
          LogicalKeyboardKey.digit5,
          control: true,
        ): const _HeadingIntent(5),
        const SingleActivator(
          LogicalKeyboardKey.digit6,
          control: true,
        ): const _HeadingIntent(6),
        // File operations
        // Ctrl+N for new document
        const SingleActivator(
          LogicalKeyboardKey.keyN,
          control: true,
        ): const _NewDocumentIntent(),
        // Ctrl+O for open
        const SingleActivator(
          LogicalKeyboardKey.keyO,
          control: true,
        ): const _OpenFileIntent(),
        // Ctrl+S for save
        const SingleActivator(
          LogicalKeyboardKey.keyS,
          control: true,
        ): const _SaveFileIntent(),
        // Ctrl+Shift+S for Save As (replaces strikethrough)
        const SingleActivator(
          LogicalKeyboardKey.keyS,
          control: true,
          shift: true,
        ): const _SaveAsIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _TogglePreviewIntent: CallbackAction<_TogglePreviewIntent>(
            onInvoke: (_) {
              _togglePreview();
              return null;
            },
          ),
          _BoldIntent: CallbackAction<_BoldIntent>(
            onInvoke: (_) {
              _wrapSelection('**');
              return null;
            },
          ),
          _ItalicIntent: CallbackAction<_ItalicIntent>(
            onInvoke: (_) {
              _wrapSelection('*');
              return null;
            },
          ),
          _StrikethroughIntent: CallbackAction<_StrikethroughIntent>(
            onInvoke: (_) {
              _wrapSelection('~~');
              return null;
            },
          ),
          _InlineCodeIntent: CallbackAction<_InlineCodeIntent>(
            onInvoke: (_) {
              _wrapSelection('`');
              return null;
            },
          ),
          _LinkIntent: CallbackAction<_LinkIntent>(
            onInvoke: (_) {
              _insertLink();
              return null;
            },
          ),
          _HeadingIntent: CallbackAction<_HeadingIntent>(
            onInvoke: (intent) {
              _insertHeading(intent.level);
              return null;
            },
          ),
          _NewDocumentIntent: CallbackAction<_NewDocumentIntent>(
            onInvoke: (_) {
              _newDocument();
              return null;
            },
          ),
          _OpenFileIntent: CallbackAction<_OpenFileIntent>(
            onInvoke: (_) {
              _openFile();
              return null;
            },
          ),
          _SaveFileIntent: CallbackAction<_SaveFileIntent>(
            onInvoke: (_) {
              _saveFile();
              return null;
            },
          ),
          _SaveAsIntent: CallbackAction<_SaveAsIntent>(
            onInvoke: (_) {
              _saveFileAs();
              return null;
            },
          ),
        },
        child: Focus(
          autofocus: true,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWideScreen = constraints.maxWidth >= _splitViewBreakpoint;

              if (isWideScreen) {
                return _buildSplitView(
                  documentState.content,
                  constraints.maxWidth,
                );
              } else {
                return _buildTabView(documentState.content);
              }
            },
          ),
        ),
      ),
    );
  }

  /// Desktop/wide layout: side-by-side split view with resizable divider
  Widget _buildSplitView(String content, double totalWidth) {
    final colorScheme = Theme.of(context).colorScheme;

    // If preview is collapsed, show only editor
    if (_isPreviewCollapsed) {
      return _wrapWithContextMenu(_buildEditorPane());
    }

    // Calculate pane widths based on split ratio
    final dividerWidth = 8.0;
    final availableWidth = totalWidth - dividerWidth;
    final editorWidth = (availableWidth * _splitRatio).clamp(
      _minPaneWidth,
      availableWidth - _minPaneWidth,
    );
    final previewWidth = availableWidth - editorWidth;

    return _wrapWithContextMenu(
      Row(
        children: [
          // Editor pane (left)
          SizedBox(
            width: editorWidth,
            child: _buildEditorPane(),
          ),
          // Resizable divider
          _buildResizableDivider(totalWidth, colorScheme),
          // Preview pane (right)
          SizedBox(
            width: previewWidth,
            child: _buildPreviewPane(content),
          ),
        ],
      ),
    );
  }

  /// Wraps a widget with a context menu for editor actions
  Widget _wrapWithContextMenu(Widget child) {
    return GestureDetector(
      onSecondaryTapDown: (details) {
        _showContextMenu(details.globalPosition);
      },
      child: child,
    );
  }

  /// Shows the context menu at the given position
  void _showContextMenu(Offset position) {
    final colorScheme = Theme.of(context).colorScheme;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromLTRB(
        position.dx,
        position.dy,
        position.dx,
        position.dy,
      ),
      items: [
        // File section header
        PopupMenuItem<String>(
          enabled: false,
          height: 32,
          child: Text(
            'File',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
        _buildContextMenuItem(
          value: 'new',
          icon: Icons.note_add_outlined,
          label: 'New',
          shortcut: 'Ctrl+N',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'open',
          icon: Icons.folder_open_outlined,
          label: 'Open',
          shortcut: 'Ctrl+O',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'save',
          icon: Icons.save_outlined,
          label: 'Save',
          shortcut: 'Ctrl+S',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'save_as',
          icon: Icons.save_as_outlined,
          label: 'Save As',
          shortcut: 'Ctrl+Shift+S',
          colorScheme: colorScheme,
        ),
        const PopupMenuDivider(),
        // Formatting submenu header
        PopupMenuItem<String>(
          enabled: false,
          height: 32,
          child: Text(
            'Format',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
        _buildContextMenuItem(
          value: 'bold',
          icon: Icons.format_bold,
          label: 'Bold',
          shortcut: 'Ctrl+B',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'italic',
          icon: Icons.format_italic,
          label: 'Italic',
          shortcut: 'Ctrl+I',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'strikethrough',
          icon: Icons.format_strikethrough,
          label: 'Strikethrough',
          shortcut: 'Ctrl+Alt+S',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'code',
          icon: Icons.code,
          label: 'Inline Code',
          shortcut: 'Ctrl+`',
          colorScheme: colorScheme,
        ),
        _buildContextMenuItem(
          value: 'link',
          icon: Icons.link,
          label: 'Insert Link',
          shortcut: 'Ctrl+K',
          colorScheme: colorScheme,
        ),
        const PopupMenuDivider(),
        // View section
        PopupMenuItem<String>(
          value: 'toggle_preview',
          child: Row(
            children: [
              Icon(
                _isPreviewCollapsed ? Icons.visibility : Icons.visibility_off,
                size: 18,
                color: colorScheme.onSurface,
              ),
              const SizedBox(width: 12),
              Text(_isPreviewCollapsed ? 'Show Preview' : 'Hide Preview'),
              const Spacer(),
              Text(
                'Ctrl+Shift+P',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurface.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      ],
    ).then((value) {
      switch (value) {
        case 'new':
          _newDocument();
        case 'open':
          _openFile();
        case 'save':
          _saveFile();
        case 'save_as':
          _saveFileAs();
        case 'toggle_preview':
          _togglePreview();
        case 'bold':
          _wrapSelection('**');
        case 'italic':
          _wrapSelection('*');
        case 'strikethrough':
          _wrapSelection('~~');
        case 'code':
          _wrapSelection('`');
        case 'link':
          _insertLink();
      }
    });
  }

  /// Helper to build a context menu item with icon, label, and shortcut
  PopupMenuItem<String> _buildContextMenuItem({
    required String value,
    required IconData icon,
    required String label,
    required String shortcut,
    required ColorScheme colorScheme,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurface),
          const SizedBox(width: 12),
          Text(label),
          const Spacer(),
          Text(
            shortcut,
            style: TextStyle(
              fontSize: 12,
              color: colorScheme.onSurface.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the draggable divider for resizing panes
  Widget _buildResizableDivider(double totalWidth, ColorScheme colorScheme) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        onHorizontalDragUpdate: (details) {
          setState(() {
            final newRatio = _splitRatio + (details.delta.dx / totalWidth);
            // Clamp to ensure minimum pane widths
            final minRatio = _minPaneWidth / totalWidth;
            final maxRatio = 1.0 - minRatio;
            _splitRatio = newRatio.clamp(minRatio, maxRatio);
          });
        },
        child: Container(
          width: 8,
          color: Colors.transparent,
          child: Center(
            child: Container(
              width: 4,
              margin: const EdgeInsets.symmetric(vertical: 48),
              decoration: BoxDecoration(
                color: colorScheme.outlineVariant.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Mobile/narrow layout: tabbed view
  Widget _buildTabView(String content) {
    return Column(
      children: [
        // Tab bar
        Material(
          color: Theme.of(context).colorScheme.surface,
          elevation: 1,
          child: TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'Edit'),
              Tab(text: 'Preview'),
            ],
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor:
                Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            indicatorColor: Theme.of(context).colorScheme.primary,
          ),
        ),
        // Tab content
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildEditorPane(),
              _buildPreviewPane(content),
            ],
          ),
        ),
      ],
    );
  }

  /// The text input area - clean, distraction-free
  Widget _buildEditorPane() {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      padding: const EdgeInsets.all(24.0),
      child: TextField(
        controller: _textController,
        scrollController: _editorScrollController,
        onChanged: _onTextChanged,
        maxLines: null,
        expands: true,
        textAlignVertical: TextAlignVertical.top,
        style: GoogleFonts.firaCode(
          fontSize: 15,
          height: 1.6,
          color: colorScheme.onSurface,
        ),
        cursorColor: colorScheme.primary,
        decoration: InputDecoration.collapsed(
          hintText: 'Start writing...',
          hintStyle: GoogleFonts.firaCode(
            fontSize: 15,
            color: colorScheme.onSurface.withOpacity(0.4),
          ),
        ),
      ),
    );
  }

  /// The Markdown preview area
  Widget _buildPreviewPane(String content) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      color: colorScheme.surface,
      child: Markdown(
        data: content,
        controller: _previewScrollController,
        selectable: true,
        padding: const EdgeInsets.all(24.0),
        styleSheet: MarkdownStyleSheet(
          // Headers
          h1: GoogleFonts.merriweather(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
            height: 1.4,
          ),
          h2: GoogleFonts.merriweather(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
            height: 1.4,
          ),
          h3: GoogleFonts.merriweather(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
            height: 1.4,
          ),
          h4: GoogleFonts.merriweather(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
            height: 1.4,
          ),
          // Body text
          p: GoogleFonts.merriweather(
            fontSize: 16,
            color: colorScheme.onSurface,
            height: 1.7,
          ),
          // Links
          a: GoogleFonts.merriweather(
            fontSize: 16,
            color: colorScheme.primary,
            decoration: TextDecoration.underline,
          ),
          // Code
          code: GoogleFonts.firaCode(
            fontSize: 14,
            backgroundColor: colorScheme.surfaceContainerHighest,
            color: colorScheme.onSurface,
          ),
          codeblockDecoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          // Blockquote
          blockquote: GoogleFonts.merriweather(
            fontSize: 16,
            fontStyle: FontStyle.italic,
            color: colorScheme.onSurface.withOpacity(0.8),
            height: 1.7,
          ),
          blockquoteDecoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: colorScheme.primary.withOpacity(0.5),
                width: 4,
              ),
            ),
          ),
          blockquotePadding: const EdgeInsets.only(left: 16),
          // Lists
          listBullet: GoogleFonts.merriweather(
            fontSize: 16,
            color: colorScheme.onSurface,
          ),
          // Horizontal rule
          horizontalRuleDecoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: colorScheme.outline.withOpacity(0.3),
                width: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
