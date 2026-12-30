import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/app_theme.dart';
import 'package:marketo/features/splash/presentation/pages/splash_page.dart';
import 'package:material_ui/material_ui.dart';

/// Golden coverage for the approved logo-only splash in all four modes:
/// Arabic Night (base), Arabic Daylight, English Night, English Daylight.
void main() {
  final List<(String, Locale, Brightness)> modes =
      <(String, Locale, Brightness)>[
        ('ar_night', const Locale('ar'), Brightness.dark),
        ('ar_daylight', const Locale('ar'), Brightness.light),
        ('en_night', const Locale('en'), Brightness.dark),
        ('en_daylight', const Locale('en'), Brightness.light),
      ];

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('splash golden: $name', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      AppColors.applyBrightness(brightness);

      await tester.pumpWidget(
        MaterialApp(
          locale: locale,
          theme: AppTheme.light(locale),
          darkTheme: AppTheme.dark(locale),
          themeMode: brightness == Brightness.dark
              ? ThemeMode.dark
              : ThemeMode.light,
          home: const SplashPage(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      await expectLater(
        find.byType(SplashPage),
        matchesGoldenFile('goldens/splash_$name.png'),
      );

      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
