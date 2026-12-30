import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/core/routing/app_routes.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/app_theme.dart';
import 'package:marketo/features/account/presentation/cubit/account_cubit.dart';
import 'package:marketo/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:marketo/features/auth/presentation/pages/new_password_page.dart';
import 'package:marketo/features/auth/presentation/pages/reset_otp_page.dart';
import 'package:marketo/features/auth/presentation/pages/verification_code_page.dart';
import 'package:marketo/features/auth/presentation/widgets/auth_chrome.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Behavior coverage for the approved email screens 06–09: email
/// OTP and reset OTP (auto-advance, paste, 60-second resend
/// countdown, 5 attempts with the remaining-attempts message,
/// 15-minute lock, 10-minute expiry), forgot password (clean
/// start, envelope at the LTR field end, anti-enumeration note,
/// rate-limited resend) and new password (focus-only rules with
/// live indicators, confirm match, same-as-old rejection).
void main() {
  setUpAll(loadAppFonts);

  const String email = 'ahmed.reda.elmekawy@gmail.com';
  const String oldPassword = 'OldPass1!';

  /// Advances the account clock injected by [pumpFlow], so code
  /// expiry and locks can be tested without waiting.
  late void Function(Duration) advanceClock;

  Future<AccountCubit> pumpFlow(
    WidgetTester tester, {
    required String initialLocation,
    Locale locale = const Locale('ar'),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
    bool issueCode = true,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    AppColors.applyBrightness(brightness);
    await LocalStore.instance.setString(StoreKeys.profile, '');
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);

    DateTime fakeNow = DateTime(2026, 12, 30, 18);
    advanceClock = (Duration duration) => fakeNow = fakeNow.add(duration);
    final AccountCubit account = AccountCubit(clock: () => fakeNow);
    await account.createAccount(
      name: 'أحمد رضا المكاوي',
      phone: '01094597301',
      email: email,
      password: oldPassword,
    );
    if (issueCode) {
      account.issueVerificationCode(email);
    }
    addTearDown(account.close);

    GoRoute placeholder(String path, String label) => GoRoute(
      path: path,
      builder: (BuildContext context, GoRouterState state) =>
          Scaffold(body: Center(child: Text(label))),
    );

    final GoRouter router = GoRouter(
      initialLocation: initialLocation,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.verificationCode,
          builder: (BuildContext context, GoRouterState state) =>
              const VerificationCodePage(target: email),
        ),
        GoRoute(
          path: AppRoutes.forgotPassword,
          builder: (BuildContext context, GoRouterState state) =>
              const ForgotPasswordPage(),
        ),
        GoRoute(
          path: AppRoutes.resetOtp,
          builder: (BuildContext context, GoRouterState state) => ResetOtpPage(
            target: state.extra is String ? state.extra! as String : email,
          ),
        ),
        GoRoute(
          path: AppRoutes.newPassword,
          builder: (BuildContext context, GoRouterState state) =>
              const NewPasswordPage(),
        ),
        placeholder(AppRoutes.signIn, 'LOGIN'),
        placeholder(AppRoutes.verifyEmail, 'VERIFY EMAIL'),
        placeholder(AppRoutes.catalog, 'HOME'),
        placeholder(AppRoutes.passwordChanged, 'PASSWORD CHANGED'),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<AccountCubit>.value(
        value: account,
        child: MaterialApp.router(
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
          routerConfig: router,
          builder: (BuildContext context, Widget? child) {
            return MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
    );
    await tester.pump();
    return account;
  }

  FilledButton primaryButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  testWidgets('email OTP Arabic Night: approved copy, geometry, clean start', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.verificationCode,
    );

    expect(tester.getSize(find.byType(Image).first), const Size(168, 68));
    expect(find.text('أدخل رمز التأكيد'), findsOneWidget);
    expect(
      find.text('أرسلنا رمزًا من 6 أرقام إلى بريدك الإلكتروني'),
      findsOneWidget,
    );
    expect(find.text(email), findsOneWidget);
    expect(
      find.text(
        'ينتقل تلقائيًا إلى الخانة التالية، ويمكنك لصق الرمز كاملًا مرة واحدة',
      ),
      findsOneWidget,
    );
    // Clean resting screen: no error, button disabled until 6 digits.
    expect(find.textContaining('غير صحيح أو انتهت صلاحيته'), findsNothing);
    expect(primaryButton(tester).onPressed, isNull);
    // 60-second resend countdown, then the try-another-email link.
    expect(find.text('إعادة إرسال الرمز بعد 1:00'), findsOneWidget);
    expect(find.text('لم يصلك الرمز؟'), findsOneWidget);
    expect(find.text('جرّب بريدًا إلكترونيًا آخر'), findsOneWidget);
    // The on-device code is announced transiently, not on the screen.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining(account.state.pendingCode!), findsOneWidget);

    final Finder back = find.byType(AuthBackButton);
    expect(tester.getSize(back), const Size(48, 48));
    expect(tester.getTopRight(back).dx, 412 - 24);
    final Finder chevron = find.byIcon(Icons.chevron_right_rounded);
    expect(tester.getCenter(chevron), tester.getCenter(back));

    // Typing fills the first box at the right in Arabic and the
    // sequence advances leftwards.
    await tester.enterText(find.byType(TextField), '48');
    await tester.pump();
    expect(tester.getCenter(find.text('4')).dx, greaterThan(412 / 2));
    expect(
      tester.getCenter(find.text('8')).dx,
      lessThan(tester.getCenter(find.text('4')).dx),
    );
    expect(primaryButton(tester).onPressed, isNull);

    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('email OTP: paste, wrong code attempts, then success to home', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.verificationCode,
    );
    final String code = account.state.pendingCode!;
    final String wrong = code == '000000' ? '111111' : '000000';

    // Pasting the whole code fills every box and enables the button.
    await tester.enterText(find.byType(TextField), wrong);
    await tester.pump();
    expect(primaryButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('تأكيد'));
    await tester.pump();
    expect(find.text('جارٍ التأكيد…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      find.text(
        'هذا الرمز غير صحيح أو انتهت صلاحيته. حاول مرة أخرى أو اطلب رمزًا جديدًا',
      ),
      findsOneWidget,
    );
    expect(find.text('تبقّت 4 محاولات قبل إيقاف الرمز مؤقتًا'), findsOneWidget);
    expect(account.state.pendingAttempts, 1);

    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تم التأكيد'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('OTP resend countdown reaches the amber link and restarts', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.resetOtp,
    );
    final String firstCode = account.state.pendingCode!;
    expect(find.text('رمز إعادة التعيين'), findsOneWidget);
    expect(find.text('تأكيد الرمز'), findsOneWidget);
    expect(find.text('إعادة إرسال الرمز بعد 1:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 59));
    expect(find.text('إعادة إرسال الرمز بعد 0:01'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('إرسال رمز جديد'), findsOneWidget);

    await tester.tap(find.text('إرسال رمز جديد'));
    await tester.pump();
    expect(find.text('إعادة إرسال الرمز بعد 1:00'), findsOneWidget);
    expect(account.state.pendingCode, isNot(firstCode));
    expect(account.state.pendingAttempts, 0);

    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('OTP locks for 15 minutes after the fifth failure', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.verificationCode,
    );
    final String code = account.state.pendingCode!;
    final String wrong = code == '000000' ? '111111' : '000000';

    for (int attempt = 1; attempt <= 5; attempt++) {
      await tester.enterText(find.byType(TextField), wrong);
      await tester.pump();
      await tester.tap(find.text('تأكيد'));
      await tester.pump(const Duration(milliseconds: 300));
    }

    expect(account.state.pendingAttempts, 5);
    expect(find.textContaining('تم إيقاف الرمز مؤقتًا'), findsOneWidget);
    final TextField field = tester.widget<TextField>(find.byType(TextField));
    expect(field.enabled, isFalse);
    expect(primaryButton(tester).onPressed, isNull);

    // After the lock the code itself has expired (10 minutes), so
    // even the right digits get the wrong/expired error and no
    // attempt is consumed.
    advanceClock(const Duration(minutes: 15, seconds: 2));
    await tester.pump(const Duration(seconds: 2));
    expect(find.textContaining('تم إيقاف الرمز مؤقتًا'), findsNothing);
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('غير صحيح أو انتهت صلاحيته'), findsOneWidget);
    expect(account.state.pendingAttempts, 5);
  });

  testWidgets('OTP code expires after 10 minutes', (WidgetTester tester) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.verificationCode,
    );
    final String code = account.state.pendingCode!;

    advanceClock(const Duration(minutes: 11));
    await tester.pump();
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('غير صحيح أو انتهت صلاحيته'), findsOneWidget);
    expect(find.textContaining('محاولات قبل إيقاف'), findsNothing);
    expect(account.state.pendingAttempts, 0);
  });

  testWidgets('forgot password: clean start, validation, generic send', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.forgotPassword,
      issueCode: false,
    );

    expect(tester.getSize(find.byType(Image).first), const Size(168, 68));
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    expect(
      find.text('أدخل بريدك الإلكتروني وسنرسل لك رمزًا لتعيين كلمة مرور جديدة'),
      findsOneWidget,
    );
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text(email), findsOneWidget); // the example hint
    expect(find.text('إرسال رمز إعادة التعيين'), findsOneWidget);
    expect(primaryButton(tester).onPressed, isNull);
    expect(find.text('العودة إلى تسجيل الدخول'), findsOneWidget);
    expect(
      find.text(
        'إذا كان البريد الإلكتروني مسجلًا لدينا، سيصلك رمز إعادة التعيين خلال دقائق',
      ),
      findsOneWidget,
    );
    expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsNothing);

    // The envelope sits at the LTR end (right) of the field.
    final Finder envelope = find.byIcon(Icons.mail_outline_rounded);
    expect(envelope, findsOneWidget);
    expect(tester.getCenter(envelope).dx, greaterThan(412 - 24 - 48));
    expect(tester.getCenter(envelope).dx, lessThan(412 - 24));

    // Invalid address: error after a submit attempt, error mark at
    // the field end instead of the envelope.
    await tester.enterText(find.byType(TextField), 'not-an-email');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsOneWidget);
    expect(find.byIcon(Icons.error_rounded), findsOneWidget);
    expect(envelope, findsNothing);

    // Valid address: success check, enabled button, generic send
    // into the reset OTP screen with a code issued for the email.
    await tester.enterText(find.byType(TextField), email);
    await tester.pump();
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    expect(primaryButton(tester).onPressed, isNotNull);
    await tester.tap(find.text('إرسال رمز إعادة التعيين'));
    await tester.pump();
    expect(find.text('جارٍ إرسال الرمز…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تم إرسال الرمز'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('رمز إعادة التعيين'), findsOneWidget);
    expect(account.state.pendingTarget, email);
    final String issued = account.state.pendingCode!;

    // Back to forgot and sending again inside the cooldown reuses
    // the same code instead of issuing a new one.
    await tester.tap(find.byType(AuthBackButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    await tester.tap(find.text('إرسال رمز إعادة التعيين'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('رمز إعادة التعيين'), findsOneWidget);
    expect(account.state.pendingCode, issued);

    await tester.pump(const Duration(seconds: 61));
  });

  testWidgets('forgot password English copy and back to sign in', (
    WidgetTester tester,
  ) async {
    await pumpFlow(
      tester,
      initialLocation: AppRoutes.forgotPassword,
      locale: const Locale('en'),
      brightness: Brightness.light,
      issueCode: false,
    );

    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Send reset code'), findsOneWidget);
    expect(find.text('Back to sign in'), findsOneWidget);
    expect(
      find.text(
        'If the email is registered with us, a reset code will arrive within a few minutes',
      ),
      findsOneWidget,
    );
    final Finder back = find.byType(AuthBackButton);
    expect(tester.getTopLeft(back).dx, 24);
    expect(find.byIcon(Icons.chevron_left_rounded), findsOneWidget);

    await tester.tap(find.text('Back to sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('new password: focus-only rules, match check, save', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpFlow(
      tester,
      initialLocation: AppRoutes.newPassword,
    );

    expect(tester.getSize(find.byType(Image).first), const Size(168, 68));
    expect(find.text('كلمة مرور جديدة'), findsOneWidget);
    expect(find.text('عيّن كلمة مرور جديدة لحسابك'), findsOneWidget);
    expect(find.text('كلمة المرور الجديدة'), findsOneWidget);
    expect(find.text('تأكيد كلمة المرور'), findsOneWidget);
    expect(find.text('حفظ كلمة المرور'), findsOneWidget);
    expect(primaryButton(tester).onPressed, isNull);
    expect(
      find.text('بعد الحفظ، سيُطلب منك تسجيل الدخول مرة أخرى على جميع أجهزتك'),
      findsOneWidget,
    );
    // Clean resting screen: no rules, no match message, no error.
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    expect(find.text('كلمتا المرور متطابقتان'), findsNothing);
    expect(find.text('كلمتا المرور غير متطابقتين'), findsNothing);
    // Both eyes at the LTR end (right) of their fields.
    final Finder eyes = find.byIcon(Icons.visibility_outlined);
    expect(eyes, findsNWidgets(2));
    for (final Element eye in eyes.evaluate()) {
      expect(
        tester.getCenter(find.byWidget(eye.widget)).dx,
        greaterThan(412 - 24 - 64),
      );
    }

    final Finder fields = find.byType(TextField);
    // Focusing the new-password field expands the four rules.
    await tester.tap(fields.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('8 أحرف على الأقل'), findsOneWidget);
    expect(find.text('يحتوي على حرف'), findsOneWidget);
    expect(find.text('يحتوي على رقم'), findsOneWidget);
    expect(find.text('يحتوي على رمز (!@#)'), findsOneWidget);

    await tester.enterText(fields.first, 'NewPass1!');
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(4));

    // Blur collapses the rules when they all pass.
    await tester.tap(fields.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('8 أحرف على الأقل'), findsNothing);

    // Mismatch, then match, with the button following.
    await tester.enterText(fields.last, 'NewPass2!');
    await tester.pump();
    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    expect(primaryButton(tester).onPressed, isNull);
    await tester.enterText(fields.last, 'NewPass1!');
    await tester.pump();
    expect(find.text('كلمتا المرور متطابقتان'), findsOneWidget);
    expect(primaryButton(tester).onPressed, isNotNull);

    // The eye toggles only its own field.
    await tester.tap(eyes.first);
    await tester.pump();
    expect(tester.widget<TextField>(fields.first).obscureText, isFalse);
    expect(tester.widget<TextField>(fields.last).obscureText, isTrue);

    await tester.tap(find.text('حفظ كلمة المرور'));
    await tester.pump();
    expect(find.text('جارٍ حفظ كلمة المرور…'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('تم حفظ كلمة المرور'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('PASSWORD CHANGED'), findsOneWidget);
    expect(account.state.signedIn, isFalse);
    expect(await account.signIn(email, 'NewPass1!'), isNull);
  });

  testWidgets('new password rejects the current password', (
    WidgetTester tester,
  ) async {
    await pumpFlow(tester, initialLocation: AppRoutes.newPassword);
    final Finder fields = find.byType(TextField);

    await tester.enterText(fields.first, oldPassword);
    await tester.enterText(fields.last, oldPassword);
    await tester.pump();
    expect(primaryButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('حفظ كلمة المرور'));
    await tester.pump();
    expect(
      find.text('كلمة المرور الجديدة يجب أن تختلف عن كلمة المرور الحالية'),
      findsOneWidget,
    );
    expect(find.text('PASSWORD CHANGED'), findsNothing);
  });

  testWidgets('new password rules summary remains after a failing blur', (
    WidgetTester tester,
  ) async {
    await pumpFlow(
      tester,
      initialLocation: AppRoutes.newPassword,
      locale: const Locale('en'),
      brightness: Brightness.light,
    );
    final Finder fields = find.byType(TextField);

    await tester.tap(fields.first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('At least 8 characters'), findsOneWidget);
    expect(find.text('Contains a symbol (!@#)'), findsOneWidget);

    await tester.enterText(fields.first, 'short');
    await tester.tap(fields.last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('At least 8 characters'), findsNothing);
    expect(find.text('Password does not meet all the rules'), findsOneWidget);
    expect(primaryButton(tester).onPressed, isNull);
  });

  testWidgets('email screens scroll without overflow at large text', (
    WidgetTester tester,
  ) async {
    await pumpFlow(
      tester,
      initialLocation: AppRoutes.newPassword,
      textScale: 1.6,
    );
    expect(tester.takeException(), isNull);

    await pumpFlow(
      tester,
      initialLocation: AppRoutes.forgotPassword,
      textScale: 1.6,
      issueCode: false,
    );
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 1));
  });
}
