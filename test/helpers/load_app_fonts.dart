import 'package:flutter/services.dart';

/// Loads the bundled Cairo/Inter fonts (and Material icons) into the
/// test engine, so widget and golden tests measure and render text
/// with the real typefaces instead of the test placeholder font.
Future<void> loadAppFonts() async {
  final Map<String, List<String>> families = <String, List<String>>{
    'Cairo': <String>[
      'assets/fonts/Cairo-400.ttf',
      'assets/fonts/Cairo-600.ttf',
      'assets/fonts/Cairo-700.ttf',
    ],
    'Inter': <String>[
      'assets/fonts/Inter-400.ttf',
      'assets/fonts/Inter-500.ttf',
      'assets/fonts/Inter-600.ttf',
      'assets/fonts/Inter-700.ttf',
    ],
    'MaterialIcons': <String>['fonts/MaterialIcons-Regular.otf'],
  };
  for (final MapEntry<String, List<String>> family in families.entries) {
    final FontLoader loader = FontLoader(family.key);
    for (final String asset in family.value) {
      loader.addFont(rootBundle.load(asset));
    }
    await loader.load();
  }
}
