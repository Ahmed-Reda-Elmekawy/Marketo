import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/core/widgets/code_input.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/app_theme.dart';
import 'package:marketo/core/theme/design_tokens.dart';
import 'package:marketo/features/account/presentation/cubit/account_cubit.dart';
import 'package:marketo/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:marketo/features/auth/presentation/pages/new_password_page.dart';
import 'package:marketo/features/auth/presentation/pages/reset_otp_page.dart';
import 'package:marketo/features/auth/presentation/pages/verification_code_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Golden coverage for the approved email screens 06–09 (email OTP
/// 55:299, forgot password 56:98, reset OTP 55:660, new password
/// 55:1045) in all four modes — Arabic Night (base), Arabic
/// Daylight, English Night, English Daylight — on the 412 x 915
/// reference frame with Android system insets. The resting screens
/// are clean as approved: no prefilled digits or password dots, no
/// errors, no password rules; the example email is a hint and the
/// resend countdown starts at 1:00.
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

  Future<void> pumpScreen(
    WidgetTester tester,
    Locale locale,
    Brightness brightness,
    Widget page,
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
      password: 'OldPass1!',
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
          home: page,
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() async {
      final BuildContext context = tester.element(find.byWidget(page));
      await precacheImage(
        AssetImage(BrandAssets.wordmarkFor(brightness)),
        context,
      );
    });
    await tester.pump();
    // The transient on-device code snackbar is not part of the
    // approved resting screen.
    ScaffoldMessenger.of(tester.element(find.byWidget(page))).clearSnackBars();
    await tester.pump();
  }

  for (final (String name, Locale locale, Brightness brightness) in modes) {
    testWidgets('email OTP golden: $name', (WidgetTester tester) async {
      await pumpScreen(
        tester,
        locale,
        brightness,
        const VerificationCodePage(target: email),
      );
      // The approved resting frame shows the next box focused.
      await tester.tap(find.byType(CodeInput));
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(
        find.byType(VerificationCodePage),
        matchesGoldenFile('goldens/email_otp_$name.png'),
      );
      await tester.pump(const Duration(seconds: 61));
    });

    testWidgets('forgot password golden: $name', (WidgetTester tester) async {
      await pumpScreen(tester, locale, brightness, const ForgotPasswordPage());
      await expectLater(
        find.byType(ForgotPasswordPage),
        matchesGoldenFile('goldens/forgot_password_$name.png'),
      );
    });

    testWidgets('reset OTP golden: $name', (WidgetTester tester) async {
      await pumpScreen(
        tester,
        locale,
        brightness,
        const ResetOtpPage(target: email),
      );
      await tester.tap(find.byType(CodeInput));
      await tester.pump(const Duration(milliseconds: 200));
      await expectLater(
        find.byType(ResetOtpPage),
        matchesGoldenFile('goldens/reset_otp_$name.png'),
      );
      await tester.pump(const Duration(seconds: 61));
    });

    testWidgets('new password golden: $name', (WidgetTester tester) async {
      await pumpScreen(tester, locale, brightness, const NewPasswordPage());
      await expectLater(
        find.byType(NewPasswordPage),
        matchesGoldenFile('goldens/new_password_$name.png'),
      );
    });
  }
}
