import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/app_theme.dart';
import 'package:marketo/core/theme/design_tokens.dart';
import 'package:marketo/features/account/presentation/cubit/account_cubit.dart';
import 'package:marketo/features/auth/presentation/pages/create_account_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Golden coverage for the approved sign-up screen (wordmark only,
/// section 2030:1117, frames 2030:1119/1145/1171/1197) in all four
/// modes — Arabic Night (base), Arabic Daylight, English Night,
/// English Daylight — on the 412 x 915 reference frame with Android
/// system insets. The fields are filled as in the approved frames:
/// the example name, email and grouped mobile number, a valid email
/// with its success check, and matching passwords with the match line.
/// A fifth golden keeps the Arabic Night password rules expanded
/// while the password field is focused.
void main() {
  setUpAll(loadAppFonts);

  final List<(String, Locale, Brightness)> modes =
      <(String, Locale, Brightness)>[
        ('ar_night', const Locale('ar'), Brightness.dark),
        ('ar_daylight', const Locale('ar'), Brightness.light),
        ('en_night', const Locale('en'), Brightness.dark),
        ('en_daylight', const Locale('en'), Brightness.light),
      ];

  Future<void> pumpSignUp(
    WidgetTester tester,
    Locale locale,
    Brightness brightness, {
    bool rulesExpanded = false,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    // Android status bar (32) and gesture bar (24) from the frame.
    tester.view.padding = const FakeViewPadding(top: 32, bottom: 24);
    addTearDown(tester.view.reset);
    AppColors.applyBrightness(brightness);
    await LocalStore.instance.setString(StoreKeys.profile, '');
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);

    await tester.pumpWidget(
      BlocProvider<AccountCubit>(
        create: (_) => AccountCubit(),
        child: MaterialApp(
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
          home: const CreateAccountPage(),
        ),
      ),
    );
    // Localizations resolve on the first frame after pumpWidget.
    await tester.pump();
    await tester.runAsync(() async {
      final BuildContext context = tester.element(
        find.byType(CreateAccountPage),
      );
      await precacheImage(
        AssetImage(BrandAssets.wordmarkFor(brightness)),
        context,
      );
    });
    await tester.pump();

    Finder field(int index) => find.byType(TextField).at(index);
    final bool arabic = locale.languageCode == 'ar';
    await tester.enterText(
      field(0),
      arabic ? 'أحمد رضا المكاوي' : 'Ahmed Reda El-Mekawy',
    );
    await tester.enterText(field(1), 'ahmed.reda.elmekawy@gmail.com');
    await tester.enterText(field(2), '01094597301');
    if (rulesExpanded) {
      // Length, letter and number pass; the symbol rule is still open.
      await tester.enterText(field(3), 'Marketo1');
      await tester.tap(field(3));
      await tester.pumpAndSettle();
    } else {
      await tester.enterText(field(3), 'Marketo1!x');
      await tester.enterText(field(4), 'Marketo1!x');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
    }
  }

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('sign up golden: $name', (WidgetTester tester) async {
      await pumpSignUp(tester, locale, brightness);

      await expectLater(
        find.byType(CreateAccountPage),
        matchesGoldenFile('goldens/sign_up_$name.png'),
      );
    });
  }

  testWidgets('sign up golden: password rules expanded', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(
      tester,
      const Locale('ar'),
      Brightness.dark,
      rulesExpanded: true,
    );

    await expectLater(
      find.byType(CreateAccountPage),
      matchesGoldenFile('goldens/sign_up_rules_ar_night.png'),
    );
  });
}
