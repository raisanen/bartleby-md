import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/available_fonts.dart';
import '../providers/settings_provider.dart';

/// A clean, minimal settings dialog for typography customization
class SettingsDialog extends ConsumerWidget {
  const SettingsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Dialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Settings',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, color: colorScheme.onSurface),
                    onPressed: () => Navigator.of(context).pop(),
                    tooltip: 'Close (Esc)',
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Editor Font Family
              _SettingsSection(
                title: 'Editor Font',
                child: _FontDropdown(
                  value: settings.editorFontFamily,
                  fonts: monospaceFonts,
                  onChanged: (font) {
                    if (font != null) {
                      ref.read(settingsProvider.notifier).setEditorFontFamily(font);
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Preview Font Family
              _SettingsSection(
                title: 'Preview Font',
                child: _FontDropdown(
                  value: settings.previewFontFamily,
                  fonts: serifSansFonts,
                  onChanged: (font) {
                    if (font != null) {
                      ref.read(settingsProvider.notifier).setPreviewFontFamily(font);
                    }
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Font Size
              _SettingsSection(
                title: 'Editor Font Size',
                child: _FontSizeControl(
                  value: settings.editorFontSize,
                  onChanged: (size) {
                    ref.read(settingsProvider.notifier).setEditorFontSize(size);
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Reset Button
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    ref.read(settingsProvider.notifier).resetToDefaults();
                  },
                  child: Text(
                    'Reset to Defaults',
                    style: TextStyle(color: colorScheme.primary),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Section wrapper with title
class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface.withOpacity(0.6),
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}

/// Dropdown for font selection with font preview
class _FontDropdown extends StatelessWidget {
  const _FontDropdown({
    required this.value,
    required this.fonts,
    required this.onChanged,
  });

  final String value;
  final List<String> fonts;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          borderRadius: BorderRadius.circular(8),
          dropdownColor: colorScheme.surface,
          items: fonts.map((font) {
            return DropdownMenuItem(
              value: font,
              child: Text(
                font,
                style: GoogleFonts.getFont(font, fontSize: 14),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}

/// Font size control with +/- buttons and display
class _FontSizeControl extends StatelessWidget {
  const _FontSizeControl({
    required this.value,
    required this.onChanged,
  });

  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Decrease button
          IconButton(
            icon: const Icon(Icons.remove, size: 20),
            onPressed: value > 10 ? () => onChanged(value - 1) : null,
            tooltip: 'Decrease font size',
          ),
          // Current size display
          Container(
            constraints: const BoxConstraints(minWidth: 50),
            alignment: Alignment.center,
            child: Text(
              '${value.round()}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: colorScheme.onSurface,
              ),
            ),
          ),
          // Increase button
          IconButton(
            icon: const Icon(Icons.add, size: 20),
            onPressed: value < 32 ? () => onChanged(value + 1) : null,
            tooltip: 'Increase font size',
          ),
        ],
      ),
    );
  }
}

/// Helper function to show the settings dialog
void showSettingsDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (context) => const SettingsDialog(),
  );
}
