/// Curated list of available fonts for the editor
///
/// These are the fonts available for selection in settings.
/// We intentionally limit the list to maintain a clean, focused experience.
library;

/// Monospace fonts for the editor input area
const List<String> monospaceFonts = [
  'Fira Code',
  'JetBrains Mono',
  'Roboto Mono',
  'Source Code Pro',
];

/// Serif and Sans-serif fonts for the preview area
const List<String> serifSansFonts = [
  'Merriweather',
  'Roboto Slab',
  'Lato',
  'Open Sans',
];

/// All available fonts combined
const List<String> allFonts = [...monospaceFonts, ...serifSansFonts];
