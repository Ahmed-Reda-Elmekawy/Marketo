import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/app_theme.dart';
import 'package:marketo/core/theme/design_tokens.dart';
import 'package:marketo/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Golden coverage for the approved onboarding guide (Proposal 6) in
/// all four modes — Arabic Night (base), Arabic Daylight, English
/// Night, English Daylight — plus steps 2 and 3 in Arabic Night, on
/// the 412 x 915 reference frame with Android system insets.
void main() {
  setUpAll(loadAppFonts);

  final List<(String, Locale, Brightness)> modes =
      <(String, Locale, Brightness)>[
        ('ar_night', const Locale('ar'), Brightness.dark),
        ('ar_daylight', const Locale('ar'), Brightness.light),
        ('en_night', const Locale('en'), Brightness.dark),
        ('en_daylight', const Locale('en'), Brightness.light),
      ];

  Future<void> pumpGuide(
    WidgetTester tester,
    Locale locale,
    Brightness brightness,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    // Android status bar (32) and gesture bar (24) from the frame.
    tester.view.padding = const FakeViewPadding(top: 32, bottom: 24);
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
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const OnboardingPage(),
      ),
    );
    // Localizations resolve on the first frame after pumpWidget.
    await tester.pump();
    await tester.runAsync(() async {
      final BuildContext context = tester.element(find.byType(OnboardingPage));
      for (final String asset in OnboardingAssets.all) {
        await precacheImage(AssetImage(asset), context);
      }
    });
    await tester.pump();
  }

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('onboarding step 1 golden: $name', (WidgetTester tester) async {
      await pumpGuide(tester, locale, brightness);

      await expectLater(
        find.byType(OnboardingPage),
        matchesGoldenFile('goldens/onboarding_step1_$name.png'),
      );
    });
  }

  testWidgets('onboarding step 2 golden: ar_night', (
    WidgetTester tester,
  ) async {
    await pumpGuide(tester, const Locale('ar'), Brightness.dark);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(OnboardingPage),
      matchesGoldenFile('goldens/onboarding_step2_ar_night.png'),
    );
  });

  testWidgets('onboarding step 3 golden: ar_night', (
    WidgetTester tester,
  ) async {
    await pumpGuide(tester, const Locale('ar'), Brightness.dark);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(OnboardingPage),
      matchesGoldenFile('goldens/onboarding_step3_ar_night.png'),
    );
  });
}
