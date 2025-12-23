import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Keys for SharedPreferences storage
class _SettingsKeys {
  static const String editorFontSize = 'editor_font_size';
  static const String editorFontFamily = 'editor_font_family';
  static const String previewFontFamily = 'preview_font_family';
}

/// Immutable state class for settings
class SettingsState {
  const SettingsState({
    this.editorFontSize = 16.0,
    this.editorFontFamily = 'Fira Code',
    this.previewFontFamily = 'Merriweather',
  });

  final double editorFontSize;
  final String editorFontFamily;
  final String previewFontFamily;

  SettingsState copyWith({
    double? editorFontSize,
    String? editorFontFamily,
    String? previewFontFamily,
  }) {
    return SettingsState(
      editorFontSize: editorFontSize ?? this.editorFontSize,
      editorFontFamily: editorFontFamily ?? this.editorFontFamily,
      previewFontFamily: previewFontFamily ?? this.previewFontFamily,
    );
  }
}

/// StateNotifier for managing settings with persistence
class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(const SettingsState()) {
    _loadSettings();
  }

  SharedPreferences? _prefs;

  /// Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    _prefs = await SharedPreferences.getInstance();

    final editorFontSize = _prefs?.getDouble(_SettingsKeys.editorFontSize) ?? 16.0;
    final editorFontFamily = _prefs?.getString(_SettingsKeys.editorFontFamily) ?? 'Fira Code';
    final previewFontFamily = _prefs?.getString(_SettingsKeys.previewFontFamily) ?? 'Merriweather';

    state = SettingsState(
      editorFontSize: editorFontSize,
      editorFontFamily: editorFontFamily,
      previewFontFamily: previewFontFamily,
    );
  }

  /// Update editor font size
  void setEditorFontSize(double size) {
    // Clamp size to reasonable bounds
    final clampedSize = size.clamp(10.0, 32.0);
    state = state.copyWith(editorFontSize: clampedSize);
    _prefs?.setDouble(_SettingsKeys.editorFontSize, clampedSize);
  }

  /// Update editor font family
  void setEditorFontFamily(String fontFamily) {
    state = state.copyWith(editorFontFamily: fontFamily);
    _prefs?.setString(_SettingsKeys.editorFontFamily, fontFamily);
  }

  /// Update preview font family
  void setPreviewFontFamily(String fontFamily) {
    state = state.copyWith(previewFontFamily: fontFamily);
    _prefs?.setString(_SettingsKeys.previewFontFamily, fontFamily);
  }

  /// Reset all settings to defaults
  void resetToDefaults() {
    state = const SettingsState();
    _prefs?.remove(_SettingsKeys.editorFontSize);
    _prefs?.remove(_SettingsKeys.editorFontFamily);
    _prefs?.remove(_SettingsKeys.previewFontFamily);
  }
}

/// Provider for settings state
final settingsProvider = StateNotifierProvider<SettingsNotifier, SettingsState>(
  (ref) => SettingsNotifier(),
);
