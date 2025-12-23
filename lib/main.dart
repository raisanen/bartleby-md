import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/theme_provider.dart';
import 'core/theme/app_theme.dart';
import 'features/editor/providers/document_provider.dart';
import 'features/editor/screens/editor_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const ProviderScope(
      child: BartlebyApp(),
    ),
  );
}

/// The root application widget
class BartlebyApp extends ConsumerWidget {
  const BartlebyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Bartleby',
      debugShowCheckedModeBanner: false,
      theme: bartlebyLight(),
      darkTheme: scrivenerDark(),
      themeMode: currentTheme == AppThemeMode.bartlebyLight
          ? ThemeMode.light
          : ThemeMode.dark,
      home: const MainShell(),
    );
  }
}

/// The main app shell with minimal AppBar and Editor
class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final isDark = currentTheme == AppThemeMode.scrivenerDark;
    final docState = ref.watch(documentProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(docState.windowTitle),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          // Theme toggle button
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: isDark ? 'Switch to Light Theme' : 'Switch to Dark Theme',
            onPressed: () {
              ref.read(themeProvider.notifier).toggleTheme();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: const EditorScreen(),
    );
  }
}
