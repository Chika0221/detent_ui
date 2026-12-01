import 'package:flutter/services.dart';

/// Loads Lucide and the bundled Manrope / IBM Plex Sans JP (with the 500 and
/// 600 Japanese weights), so screenshots draw real glyphs.
Future<void> loadGalleryFonts() async {
  await (FontLoader('packages/forui_lucide/ForuiLucideIcons')
        ..addFont(rootBundle.load('packages/forui_lucide/assets/lucide.ttf')))
      .load();
  await (FontLoader('packages/detent_ui/Manrope')..addFont(
        rootBundle.load('packages/detent_ui/assets/fonts/Manrope.ttf'),
      ))
      .load();
  final jp = FontLoader('packages/detent_ui/IBM Plex Sans JP');
  for (final weight in ['Regular', 'Medium', 'SemiBold']) {
    jp.addFont(
      rootBundle.load(
        'packages/detent_ui/assets/fonts/IBMPlexSansJP-$weight.ttf',
      ),
    );
  }
  await jp.load();
}
