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
import 'package:marketo/features/auth/presentation/pages/verify_email_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Golden coverage for the approved verify-email screen (wordmark
/// only, section 2030:1280) in all four modes — Arabic Night
/// (base), Arabic Daylight, English Night, English Daylight — on
/// the 412 x 915 reference frame with Android system insets, plus
/// the Flow A edit state (05A) and Flow B success state (05B)
/// with its banner and 00:45 resend countdown in all four modes.
void main() {
  setUpAll(loadAppFonts);

  const String email = 'ahmed.reda.elmekawy@gmail.com';

  final List<(String, Locale, Brightness)> modes =
      <(String, Locale, Brightness)>[
        ('ar_night', const Locale('ar'), Brightness.dark),
        ('ar_daylight', const Locale('ar'), Brightness.light),
        ('en_night', const Locale('en'), Brightness.dark),
        ('en_daylight', const Locale('en'), Brightness.light),
      ];

  Future<void> pumpVerify(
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

    final AccountCubit account = AccountCubit();
    await account.createAccount(
      name: 'أحمد رضا المكاوي',
      phone: '01094597301',
      email: email,
      password: 'Marketo1!x',
    );
    account.issueVerificationCode(email);
    addTearDown(account.close);

    await tester.pumpWidget(
      BlocProvider<AccountCubit>.value(
        value: account,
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
          home: const VerifyEmailPage(target: email, phone: '01094597301'),
        ),
      ),
    );
    // Localizations resolve on the first frame after pumpWidget.
    await tester.pump();
    await tester.runAsync(() async {
      final BuildContext context = tester.element(find.byType(VerifyEmailPage));
      await precacheImage(
        AssetImage(BrandAssets.wordmarkFor(brightness)),
        context,
      );
      await precacheImage(const AssetImage(VerifyEmailAssets.parcel), context);
    });
    await tester.pump();
  }

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('verify email golden: $name', (WidgetTester tester) async {
      await pumpVerify(tester, locale, brightness);

      await expectLater(
        find.byType(VerifyEmailPage),
        matchesGoldenFile('goldens/verify_email_$name.png'),
      );
    });
  }

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('change email golden: $name', (WidgetTester tester) async {
      await pumpVerify(tester, locale, brightness);

      await tester.tap(
        find.text(
          locale.languageCode == 'ar'
              ? 'تغيير البريد الإلكتروني'
              : 'Change email address',
        ),
      );
      await tester.pump();
      // The field is focused with the current address selected, as in
      // Flow A; drop the selection highlight for a stable golden.
      final TextField field = tester.widget<TextField>(find.byType(TextField));
      field.controller?.selection = TextSelection.collapsed(
        offset: field.controller!.text.length,
      );
      await tester.pump();

      await expectLater(
        find.byType(VerifyEmailPage),
        matchesGoldenFile('goldens/change_email_$name.png'),
      );
    });

    testWidgets('email updated golden: $name', (WidgetTester tester) async {
      await pumpVerify(tester, locale, brightness);

      await tester.tap(
        find.text(
          locale.languageCode == 'ar'
              ? 'تغيير البريد الإلكتروني'
              : 'Change email address',
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ahmed.new@example.com');
      await tester.tap(
        find.text(
          locale.languageCode == 'ar'
              ? 'حفظ وإعادة إرسال الرمز'
              : 'Save and resend code',
        ),
      );
      await tester.pump();
      await tester.pump();

      await expectLater(
        find.byType(VerifyEmailPage),
        matchesGoldenFile('goldens/email_updated_$name.png'),
      );

      // Let the countdown finish so no timer outlives the test.
      await tester.pump(const Duration(seconds: 45));
    });
  }
}
