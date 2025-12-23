import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/providers/theme_provider.dart';

/// The main home screen - placeholder until editor is built
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(themeProvider);
    final isDark = currentTheme == AppThemeMode.scrivenerDark;

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // App title with Fira Code (editor font)
            Text(
              'Hello Bartleby',
              style: GoogleFonts.firaCode(
                fontSize: 32,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '"I would prefer not to."',
              style: GoogleFonts.merriweather(
                fontSize: 16,
                fontStyle: FontStyle.italic,
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
            const SizedBox(height: 48),
            // Theme toggle button
            FilledButton.tonalIcon(
              onPressed: () {
                ref.read(themeProvider.notifier).toggleTheme();
              },
              icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
              label: Text(
                isDark ? 'Switch to Bartleby Light' : 'Switch to Scrivener Dark',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
