import 'package:flutter/material.dart';

/// A custom TextEditingController that highlights the current line
/// using text color (not background color).
class LineHighlightController extends TextEditingController {
  /// Color for the active (current) line text
  Color activeLineColor;

  /// Color for inactive lines text
  Color inactiveLineColor;

  /// The text style to use as base
  TextStyle baseStyle;

  LineHighlightController({
    super.text,
    required this.activeLineColor,
    required this.inactiveLineColor,
    required this.baseStyle,
  });

  /// Update colors (e.g., when theme changes)
  void updateColors({
    required Color activeLineColor,
    required Color inactiveLineColor,
  }) {
    this.activeLineColor = activeLineColor;
    this.inactiveLineColor = inactiveLineColor;
    // Trigger rebuild
    notifyListeners();
  }

  /// Update base style (e.g., when theme changes)
  void updateStyle(TextStyle style) {
    baseStyle = style;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final text = this.text;
    final cursorPosition = selection.isValid ? selection.baseOffset : 0;

    // Find the current line bounds
    final (currentLineStart, currentLineEnd) = _findCurrentLineBounds(
      text,
      cursorPosition,
    );

    // Build spans for each section
    final List<TextSpan> spans = [];

    // Text before current line (inactive)
    if (currentLineStart > 0) {
      spans.add(TextSpan(
        text: text.substring(0, currentLineStart),
        style: baseStyle.copyWith(color: inactiveLineColor),
      ));
    }

    // Current line (active)
    if (currentLineEnd > currentLineStart) {
      spans.add(TextSpan(
        text: text.substring(currentLineStart, currentLineEnd),
        style: baseStyle.copyWith(color: activeLineColor),
      ));
    }

    // Text after current line (inactive)
    if (currentLineEnd < text.length) {
      spans.add(TextSpan(
        text: text.substring(currentLineEnd),
        style: baseStyle.copyWith(color: inactiveLineColor),
      ));
    }

    // Handle empty text
    if (spans.isEmpty) {
      return TextSpan(
        text: '',
        style: baseStyle.copyWith(color: activeLineColor),
      );
    }

    return TextSpan(children: spans);
  }

  /// Find the start and end indices of the line containing the cursor
  (int, int) _findCurrentLineBounds(String text, int cursorPosition) {
    if (text.isEmpty) {
      return (0, 0);
    }

    // Clamp cursor position to valid range
    final pos = cursorPosition.clamp(0, text.length);

    // Find line start (search backwards for newline)
    int lineStart = pos;
    while (lineStart > 0 && text[lineStart - 1] != '\n') {
      lineStart--;
    }

    // Find line end (search forwards for newline)
    int lineEnd = pos;
    while (lineEnd < text.length && text[lineEnd] != '\n') {
      lineEnd++;
    }

    // Include the newline character in the current line span
    // This ensures proper highlighting of the entire line
    if (lineEnd < text.length && text[lineEnd] == '\n') {
      lineEnd++;
    }

    return (lineStart, lineEnd);
  }
}
