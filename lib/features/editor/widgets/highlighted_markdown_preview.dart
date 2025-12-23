import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';

/// Represents a block of markdown content with line range
class _MarkdownBlock {
  final String content;
  final int startLine;
  final int endLine;

  _MarkdownBlock({
    required this.content,
    required this.startLine,
    required this.endLine,
  });
}

/// A markdown preview widget that highlights the block corresponding to the cursor line
class HighlightedMarkdownPreview extends StatelessWidget {
  const HighlightedMarkdownPreview({
    super.key,
    required this.content,
    required this.currentLineNumber,
    required this.scrollController,
    this.previewFontFamily = 'Merriweather',
  });

  /// The raw markdown content
  final String content;

  /// The current line number in the editor (0-based)
  final int currentLineNumber;

  /// Scroll controller for synchronized scrolling
  final ScrollController scrollController;

  /// Font family for the preview text
  final String previewFontFamily;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final blocks = _parseIntoBlocks(content);
    final activeBlockIndex = _findActiveBlockIndex(blocks, currentLineNumber);

    return Container(
      color: colorScheme.surface,
      child: ListView.builder(
        controller: scrollController,
        padding: const EdgeInsets.all(24.0),
        itemCount: blocks.length,
        itemBuilder: (context, index) {
          final block = blocks[index];
          final isActive = index == activeBlockIndex;

          return _HighlightedBlock(
            content: block.content,
            isActive: isActive,
            colorScheme: colorScheme,
            fontFamily: previewFontFamily,
          );
        },
      ),
    );
  }

  /// Parse markdown content into blocks based on blank lines
  List<_MarkdownBlock> _parseIntoBlocks(String content) {
    final lines = content.split('\n');
    final blocks = <_MarkdownBlock>[];

    int currentBlockStart = 0;
    final currentBlockLines = <String>[];

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];

      if (line.trim().isEmpty && currentBlockLines.isNotEmpty) {
        // End current block
        blocks.add(_MarkdownBlock(
          content: currentBlockLines.join('\n'),
          startLine: currentBlockStart,
          endLine: i - 1,
        ));
        currentBlockLines.clear();
        currentBlockStart = i + 1;
      } else if (line.trim().isNotEmpty) {
        if (currentBlockLines.isEmpty) {
          currentBlockStart = i;
        }
        currentBlockLines.add(line);
      }
    }

    // Add final block if any
    if (currentBlockLines.isNotEmpty) {
      blocks.add(_MarkdownBlock(
        content: currentBlockLines.join('\n'),
        startLine: currentBlockStart,
        endLine: lines.length - 1,
      ));
    }

    return blocks;
  }

  /// Find which block contains the current line
  int _findActiveBlockIndex(List<_MarkdownBlock> blocks, int lineNumber) {
    for (int i = 0; i < blocks.length; i++) {
      if (lineNumber >= blocks[i].startLine && lineNumber <= blocks[i].endLine) {
        return i;
      }
    }
    // If cursor is on a blank line, find the nearest block
    for (int i = 0; i < blocks.length; i++) {
      if (lineNumber < blocks[i].startLine) {
        return i > 0 ? i - 1 : 0;
      }
    }
    return blocks.isNotEmpty ? blocks.length - 1 : -1;
  }
}

/// A single highlighted markdown block
class _HighlightedBlock extends StatelessWidget {
  const _HighlightedBlock({
    required this.content,
    required this.isActive,
    required this.colorScheme,
    required this.fontFamily,
  });

  final String content;
  final bool isActive;
  final ColorScheme colorScheme;
  final String fontFamily;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? colorScheme.primary.withOpacity(0.1)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(4),
        border: isActive
            ? Border(
                left: BorderSide(
                  color: colorScheme.primary,
                  width: 3,
                ),
              )
            : null,
      ),
      child: MarkdownBody(
        data: content,
        selectable: true,
        styleSheet: _buildStyleSheet(),
      ),
    );
  }

  MarkdownStyleSheet _buildStyleSheet() {
    return MarkdownStyleSheet(
      // Headers
      h1: GoogleFonts.getFont(
        fontFamily,
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
        height: 1.4,
      ),
      h2: GoogleFonts.getFont(
        fontFamily,
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: colorScheme.onSurface,
        height: 1.4,
      ),
      h3: GoogleFonts.getFont(
        fontFamily,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
        height: 1.4,
      ),
      h4: GoogleFonts.getFont(
        fontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        color: colorScheme.onSurface,
        height: 1.4,
      ),
      // Body text
      p: GoogleFonts.getFont(
        fontFamily,
        fontSize: 16,
        color: colorScheme.onSurface,
        height: 1.7,
      ),
      // Links
      a: GoogleFonts.getFont(
        fontFamily,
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
      blockquote: GoogleFonts.getFont(
        fontFamily,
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
      listBullet: GoogleFonts.getFont(
        fontFamily,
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
    );
  }
}
