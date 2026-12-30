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
import 'package:marketo/features/auth/presentation/pages/verify_email_page.dart';
import 'package:marketo/features/auth/presentation/widgets/auth_chrome.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Behavior coverage for the approved verify-email screen
/// (section 2030:1280): wordmark-only landing with the parcel
/// artwork and full LTR email, resend with its 00:45 mm:ss
/// countdown, the in-place change-email edit (invalid format,
/// already used, cancel unchanged, save lands on the success
/// banner with a new code), and the existing code-entry flow into
/// phone verification / home.
void main() {
  setUpAll(loadAppFonts);

  const String email = 'ahmed.reda.elmekawy@gmail.com';

  Future<AccountCubit> pumpVerify(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
    String phone = '01094597301',
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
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

    GoRoute placeholder(String path, String label) => GoRoute(
      path: path,
      builder: (BuildContext context, GoRouterState state) =>
          Scaffold(body: Center(child: Text(label))),
    );

    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.verifyEmail,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.verifyEmail,
          builder: (BuildContext context, GoRouterState state) =>
              VerifyEmailPage(target: email, phone: phone),
        ),
        placeholder(AppRoutes.signIn, 'LOGIN'),
        placeholder(AppRoutes.verifyPhone, 'VERIFY PHONE'),
        placeholder(AppRoutes.catalog, 'HOME'),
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

  Finder richTextContaining(String part) => find.byWidgetPredicate(
    (Widget widget) =>
        widget is RichText && widget.text.toPlainText().contains(part),
  );

  testWidgets('Arabic Night landing shows the approved copy and geometry', (
    WidgetTester tester,
  ) async {
    await pumpVerify(tester);

    // The brush wordmark alone, at its approved 168 x 68 size.
    expect(tester.getSize(find.byType(Image).first), const Size(168, 68));
    // The parcel artwork at 364 x 224.
    expect(tester.getSize(find.byType(Image).last), const Size(364, 224));
    expect(find.text('تأكيد البريد الإلكتروني'), findsOneWidget);
    expect(richTextContaining(email), findsOneWidget);
    expect(find.text('إدخال رمز التأكيد'), findsOneWidget);
    expect(find.text('إعادة إرسال الرمز'), findsOneWidget);
    expect(find.text('تغيير البريد الإلكتروني'), findsOneWidget);
    expect(
      find.text(
        'الرمز صالح لمدة 10 دقائق. إذا لم يصلك، تحقق من مجلد الرسائل غير المرغوب فيها.',
      ),
      findsOneWidget,
    );

    // Back button: 48 x 48 at the start (right in RTL) with the
    // chevron centered inside and pointing right.
    final Finder back = find.byType(AuthBackButton);
    expect(tester.getSize(back), const Size(48, 48));
    expect(tester.getTopRight(back).dx, 412 - 24);
    final Finder chevron = find.byIcon(Icons.chevron_right_rounded);
    expect(chevron, findsOneWidget);
    expect(tester.getCenter(chevron), tester.getCenter(back));
  });

  testWidgets('English landing mirrors with a left-pointing chevron', (
    WidgetTester tester,
  ) async {
    await pumpVerify(
      tester,
      locale: const Locale('en'),
      brightness: Brightness.light,
    );

    expect(find.text('Verify your email'), findsOneWidget);
    expect(richTextContaining(email), findsOneWidget);
    expect(find.text('Enter verification code'), findsOneWidget);
    expect(find.text('Resend code'), findsOneWidget);
    expect(find.text('Change email address'), findsOneWidget);

    final Finder back = find.byType(AuthBackButton);
    expect(tester.getTopLeft(back).dx, 24);
    final Finder chevron = find.byIcon(Icons.chevron_left_rounded);
    expect(chevron, findsOneWidget);
    expect(tester.getCenter(chevron), tester.getCenter(back));
  });

  testWidgets('resend issues a new code and counts down from 00:45', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpVerify(tester);
    final String? firstCode = account.state.pendingCode;

    await tester.tap(find.text('إعادة إرسال الرمز'));
    await tester.pump();

    expect(find.text('إعادة إرسال الرمز خلال 00:45'), findsOneWidget);
    expect(account.state.pendingTarget, email);
    expect(account.state.pendingCode, isNot(firstCode));
    // The resend button is disabled while counting down.
    final OutlinedButton button = tester.widget<OutlinedButton>(
      find.byType(OutlinedButton),
    );
    expect(button.onPressed, isNull);

    await tester.pump(const Duration(seconds: 44));
    expect(find.text('إعادة إرسال الرمز خلال 00:01'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('إعادة إرسال الرمز'), findsOneWidget);
    final OutlinedButton enabled = tester.widget<OutlinedButton>(
      find.byType(OutlinedButton),
    );
    expect(enabled.onPressed, isNotNull);
  });

  testWidgets('change email opens in place and cancel returns unchanged', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpVerify(tester);
    final String? code = account.state.pendingCode;

    await tester.tap(find.text('تغيير البريد الإلكتروني'));
    await tester.pump();

    expect(find.text('البريد الإلكتروني الجديد'), findsOneWidget);
    expect(find.text('حفظ وإعادة إرسال الرمز'), findsOneWidget);
    expect(find.text('إلغاء'), findsOneWidget);
    expect(find.text('لن يتم تغيير أي بيانات أخرى في حسابك.'), findsOneWidget);
    final TextField field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, email);

    await tester.enterText(find.byType(TextField), 'other@example.com');
    await tester.tap(find.text('إلغاء'));
    await tester.pump();

    // Back on the landing state, nothing changed.
    expect(find.text('إدخال رمز التأكيد'), findsOneWidget);
    expect(richTextContaining(email), findsOneWidget);
    expect(account.state.account?.email, email);
    expect(account.state.pendingCode, code);
  });

  testWidgets('invalid format and already-used emails show inline errors', (
    WidgetTester tester,
  ) async {
    await pumpVerify(tester);

    await tester.tap(find.text('تغيير البريد الإلكتروني'));
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'not-an-email');
    await tester.tap(find.text('حفظ وإعادة إرسال الرمز'));
    await tester.pump();
    expect(find.text('يرجى إدخال بريد إلكتروني صحيح'), findsOneWidget);
    expect(find.text('حفظ وإعادة إرسال الرمز'), findsOneWidget);

    await tester.enterText(find.byType(TextField), email);
    await tester.tap(find.text('حفظ وإعادة إرسال الرمز'));
    await tester.pump();
    expect(find.text('هذا البريد الإلكتروني مستخدم بالفعل'), findsOneWidget);
    expect(find.text('حفظ وإعادة إرسال الرمز'), findsOneWidget);
  });

  testWidgets(
    'saving a new email updates the account, resends and shows Flow B',
    (WidgetTester tester) async {
      final AccountCubit account = await pumpVerify(tester);
      final String oldCode = account.state.pendingCode!;

      await tester.tap(find.text('تغيير البريد الإلكتروني'));
      await tester.pump();
      await tester.enterText(find.byType(TextField), 'ahmed.new@example.com');
      await tester.tap(find.text('حفظ وإعادة إرسال الرمز'));
      await tester.pump();
      await tester.pump();

      expect(find.text('تم تحديث البريد وإعادة إرسال الرمز'), findsOneWidget);
      expect(richTextContaining('ahmed.new@example.com'), findsOneWidget);
      expect(find.text('إعادة إرسال الرمز خلال 00:45'), findsOneWidget);
      expect(account.state.account?.email, 'ahmed.new@example.com');
      // Name and phone survive the edit untouched.
      expect(account.state.account?.name, 'أحمد رضا المكاوي');
      expect(account.state.account?.phone, '01094597301');
      // The old code is invalidated; a new one targets the new email.
      expect(account.state.pendingTarget, 'ahmed.new@example.com');
      expect(account.verifyCode(oldCode, clearOnSuccess: false), isFalse);

      // Let the countdown finish so no timer outlives the test.
      await tester.pump(const Duration(seconds: 45));
    },
  );

  testWidgets('code entry keeps the existing verification flow', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpVerify(tester);
    final String code = account.state.pendingCode!;

    await tester.tap(find.text('إدخال رمز التأكيد'));
    await tester.pump();
    expect(find.text('تأكيد'), findsOneWidget);

    // A wrong code shows the error and stays on the screen.
    final String wrong = code == '000000' ? '111111' : '000000';
    await tester.enterText(find.byType(TextField), wrong);
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('الرمز غير صحيح، أعد المحاولة.'), findsOneWidget);

    // The correct code continues to phone verification, as before.
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('VERIFY PHONE'), findsOneWidget);
  });

  testWidgets('correct code without a phone goes to the shopping home', (
    WidgetTester tester,
  ) async {
    final AccountCubit account = await pumpVerify(tester, phone: '');
    final String code = account.state.pendingCode!;

    await tester.tap(find.text('إدخال رمز التأكيد'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), code);
    await tester.pump();
    await tester.tap(find.text('تأكيد'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('back from the landing state returns to login', (
    WidgetTester tester,
  ) async {
    await pumpVerify(tester);

    await tester.tap(find.byType(AuthBackButton));
    await tester.pump();
    expect(find.text('LOGIN'), findsOneWidget);
  });

  testWidgets('large fonts scroll instead of overflowing', (
    WidgetTester tester,
  ) async {
    await pumpVerify(tester, textScale: 2);

    expect(find.text('تأكيد البريد الإلكتروني'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('تغيير البريد الإلكتروني'),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('تغيير البريد الإلكتروني'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
