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
import 'package:marketo/features/auth/presentation/pages/sign_in_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Golden coverage for the approved login screen (wordmark only,
/// frames 2037:1067/1118/1169/1220) in all four modes — Arabic Night
/// (base), Arabic Daylight, English Night, English Daylight — on the
/// 412 x 915 reference frame with Android system insets. The fields
/// are filled as in the approved frames: a valid email with its
/// success check and the password field focused.
void main() {
  setUpAll(loadAppFonts);

  final List<(String, Locale, Brightness)> modes =
      <(String, Locale, Brightness)>[
        ('ar_night', const Locale('ar'), Brightness.dark),
        ('ar_daylight', const Locale('ar'), Brightness.light),
        ('en_night', const Locale('en'), Brightness.dark),
        ('en_daylight', const Locale('en'), Brightness.light),
      ];

  Future<void> pumpLogin(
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
          home: const SignInPage(),
        ),
      ),
    );
    // Localizations resolve on the first frame after pumpWidget.
    await tester.pump();
    await tester.runAsync(() async {
      final BuildContext context = tester.element(find.byType(SignInPage));
      await precacheImage(
        AssetImage(BrandAssets.wordmarkFor(brightness)),
        context,
      );
    });
    await tester.pump();

    await tester.enterText(find.byType(TextField).first, 'ahmed@example.com');
    await tester.enterText(find.byType(TextField).last, 'password123');
    await tester.tap(find.byType(TextField).last);
    await tester.pump();
  }

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('login golden: $name', (WidgetTester tester) async {
      await pumpLogin(tester, locale, brightness);

      await expectLater(
        find.byType(SignInPage),
        matchesGoldenFile('goldens/sign_in_$name.png'),
      );
    });
  }
}
