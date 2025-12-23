import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../providers/document_provider.dart';

/// Intent for toggling the preview pane
class _TogglePreviewIntent extends Intent {
  const _TogglePreviewIntent();
}

/// The main editor screen with responsive split/tab layout
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key});

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen>
    with SingleTickerProviderStateMixin {
  late final TextEditingController _textController;
  late final TabController _tabController;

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

    // Initialize controller with current document content
    final initialContent = ref.read(documentProvider).content;
    _textController = TextEditingController(text: initialContent);
  }

  @override
  void dispose() {
    _textController.dispose();
    _tabController.dispose();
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
      },
      child: Actions(
        actions: <Type, Action<Intent>>{
          _TogglePreviewIntent: CallbackAction<_TogglePreviewIntent>(
            onInvoke: (_) {
              _togglePreview();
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
      if (value == 'toggle_preview') {
        _togglePreview();
      }
    });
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
