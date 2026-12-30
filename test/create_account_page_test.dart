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
import 'package:marketo/features/auth/presentation/pages/create_account_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Behavior coverage for the approved sign-up screen (wordmark only):
/// copy in both languages, back-button geometry and direction, the
/// clean start with example hints, name / email / Egyptian mobile
/// validation, the password rules that expand only on focus, confirm
/// matching, the LTR-end status and eye icons, and the existing
/// account-creation flow into email verification.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSignUp(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    AppColors.applyBrightness(brightness);
    await LocalStore.instance.setString(StoreKeys.profile, '');
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);

    GoRoute placeholder(String path, String label) => GoRoute(
      path: path,
      builder: (BuildContext context, GoRouterState state) =>
          Scaffold(body: Center(child: Text(label))),
    );

    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.createAccount,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.createAccount,
          builder: (BuildContext context, GoRouterState state) =>
              const CreateAccountPage(),
        ),
        placeholder(AppRoutes.signIn, 'LOGIN'),
        placeholder(AppRoutes.verifyEmail, 'VERIFY'),
        placeholder(AppRoutes.catalog, 'HOME'),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<AccountCubit>(
        create: (_) => AccountCubit(),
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
  }

  Finder field(int index) => find.byType(TextField).at(index);
  Finder nameField() => field(0);
  Finder emailField() => field(1);
  Finder phoneField() => field(2);
  Finder passwordField() => field(3);
  Finder confirmField() => field(4);
  Finder primaryButton() => find.byType(FilledButton);

  Future<void> fillValid(WidgetTester tester) async {
    await tester.enterText(nameField(), 'أحمد رضا المكاوي');
    await tester.enterText(emailField(), 'ahmed.reda.elmekawy@gmail.com');
    await tester.enterText(phoneField(), '01094597301');
    await tester.enterText(passwordField(), 'Marketo1!x');
    await tester.enterText(confirmField(), 'Marketo1!x');
    await tester.pump();
  }

  testWidgets('Arabic Night starts clean with the approved copy', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester);

    // The brush wordmark alone, at its approved 168 x 68 size.
    expect(tester.getSize(find.byType(Image)), const Size(168, 68));
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(
      find.text('أنشئ حسابك لمتابعة طلباتك وإتمام مشترياتك'),
      findsOneWidget,
    );
    expect(find.text('الاسم بالكامل'), findsOneWidget);
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('رقم الهاتف المحمول'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    expect(find.text('تأكيد كلمة المرور'), findsOneWidget);
    expect(find.text('إنشاء الحساب'), findsOneWidget);
    expect(find.text('لديك حساب بالفعل؟'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('بإنشاء الحساب، أنت توافق على'), findsOneWidget);
    expect(find.text('الشروط والأحكام وسياسة الخصوصية'), findsOneWidget);

    // The approved examples are hints, not values.
    expect(find.text('أحمد رضا المكاوي'), findsOneWidget);
    expect(find.text('ahmed.reda.elmekawy@gmail.com'), findsOneWidget);
    expect(find.text('0109 459 7301'), findsOneWidget);

    // Clean start: no errors, no password rules, no match line.
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    expect(find.text('كلمة المرور لا تحقق جميع القواعد'), findsNothing);
    expect(find.text('كلمتا المرور متطابقتان'), findsNothing);
    expect(find.text('كلمتا المرور غير متطابقتين'), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    expect(find.byIcon(Icons.error_rounded), findsNothing);

    // Back button: 48 x 48 at the start edge (right in RTL), chevron
    // pointing right and centered inside the frame.
    final Finder chevron = find.byIcon(Icons.chevron_right_rounded);
    expect(chevron, findsOneWidget);
    final Rect chevronRect = tester.getRect(chevron);
    expect(chevronRect.center.dx, greaterThan(412 / 2));
    expect(chevronRect.center.dy, lessThan(120));

    // Uniform field geometry and a disabled 56 dp primary button.
    for (int i = 0; i < 5; i++) {
      final Finder frame = find
          .ancestor(of: field(i), matching: find.byType(Container))
          .first;
      expect(tester.getSize(frame).height, 52);
    }
    expect(tester.getSize(primaryButton()).height, 56);
    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNull);
  });

  testWidgets('name, email and mobile validate on blur only', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester);

    await tester.enterText(emailField(), 'not-an-email');
    await tester.pump();
    // Still focused: no error yet, and no status mark.
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsNothing);

    await tester.tap(phoneField());
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
    // The error mark sits at the LTR end (right) even in Arabic.
    final Rect errorIcon = tester.getRect(find.byIcon(Icons.error_rounded));
    expect(errorIcon.center.dx, greaterThan(412 / 2));

    await tester.enterText(emailField(), 'ahmed.reda.elmekawy@gmail.com');
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsNothing);
    final Rect checkIcon = tester.getRect(find.byIcon(Icons.check_rounded));
    expect(checkIcon.center.dx, greaterThan(412 / 2));

    // The mobile number groups as it is typed and must be an Egyptian
    // 11-digit number starting with 01.
    await tester.enterText(phoneField(), '0109459730');
    await tester.pump();
    expect(
      tester.widget<TextField>(phoneField()).controller!.text,
      '0109 459 730',
    );
    await tester.tap(nameField());
    await tester.pump();
    expect(
      find.text('يرجى إدخال رقم هاتف محمول مصري صحيح مكوّن من 11 رقمًا'),
      findsOneWidget,
    );

    await tester.enterText(phoneField(), '01094597301');
    await tester.pump();
    expect(
      tester.widget<TextField>(phoneField()).controller!.text,
      '0109 459 7301',
    );
    expect(
      find.text('يرجى إدخال رقم هاتف محمول مصري صحيح مكوّن من 11 رقمًا'),
      findsNothing,
    );

    await tester.enterText(nameField(), 'أ');
    await tester.tap(emailField());
    await tester.pump();
    expect(find.text('أدخل الاسم بالكامل'), findsOneWidget);
    await tester.enterText(nameField(), 'أحمد رضا المكاوي');
    await tester.pump();
    expect(find.text('أدخل الاسم بالكامل'), findsNothing);
  });

  testWidgets('password rules expand on focus with live indicators', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester);

    await tester.tap(passwordField());
    await tester.pumpAndSettle();
    expect(find.text('8 أحرف على الأقل'), findsOneWidget);
    expect(find.text('حرف'), findsOneWidget);
    expect(find.text('رقم'), findsOneWidget);
    expect(find.text('رمز (!@#)'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsNothing);
    expect(find.byIcon(Icons.circle_outlined), findsNWidgets(4));

    // A letter alone satisfies exactly one rule.
    await tester.enterText(passwordField(), 'abc');
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.byIcon(Icons.circle_outlined), findsNWidgets(3));

    // Leaving with unmet rules collapses them into a short error.
    await tester.tap(nameField());
    await tester.pumpAndSettle();
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    expect(find.text('كلمة المرور لا تحقق جميع القواعد'), findsOneWidget);
    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNull);

    // Meeting every rule collapses cleanly on blur, with no error.
    await tester.enterText(passwordField(), 'Marketo1!x');
    await tester.pump();
    expect(find.byIcon(Icons.check_circle_rounded), findsNWidgets(4));
    await tester.tap(confirmField());
    await tester.pumpAndSettle();
    expect(find.text('8 أحرف على الأقل'), findsNothing);
    expect(find.text('كلمة المرور لا تحقق جميع القواعد'), findsNothing);
  });

  testWidgets('confirm checks the match and both eyes toggle', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester);

    await tester.enterText(passwordField(), 'Marketo1!x');
    await tester.enterText(confirmField(), 'Marketo1!y');
    await tester.pump();
    expect(find.text('كلمتا المرور غير متطابقتين'), findsOneWidget);
    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNull);

    await tester.enterText(confirmField(), 'Marketo1!x');
    await tester.pump();
    expect(find.text('كلمتا المرور غير متطابقتين'), findsNothing);
    expect(find.text('كلمتا المرور متطابقتان'), findsOneWidget);

    // Eyes sit at the LTR end (right) and carry TalkBack labels.
    expect(find.byTooltip('إظهار كلمة المرور'), findsOneWidget);
    expect(find.byTooltip('إظهار تأكيد كلمة المرور'), findsOneWidget);
    final Rect eyeRect = tester.getRect(
      find.byIcon(Icons.visibility_outlined).first,
    );
    expect(eyeRect.center.dx, greaterThan(412 / 2));

    expect(tester.widget<TextField>(passwordField()).obscureText, isTrue);
    await tester.tap(find.byTooltip('إظهار كلمة المرور'));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField()).obscureText, isFalse);
    expect(find.byTooltip('إخفاء كلمة المرور'), findsOneWidget);

    expect(tester.widget<TextField>(confirmField()).obscureText, isTrue);
    await tester.tap(find.byTooltip('إظهار تأكيد كلمة المرور'));
    await tester.pump();
    expect(tester.widget<TextField>(confirmField()).obscureText, isFalse);
    expect(find.byTooltip('إخفاء تأكيد كلمة المرور'), findsOneWidget);
  });

  testWidgets('creating the account goes to email verification', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester);
    await fillValid(tester);

    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNotNull);
    await tester.tap(primaryButton());
    await tester.pumpAndSettle();

    expect(find.text('VERIFY'), findsOneWidget);
    expect(LocalStore.instance.getBool(StoreKeys.signedIn), isTrue);
    final Map<String, dynamic>? profile = LocalStore.instance.getJson(
      StoreKeys.profile,
    );
    expect(profile?['name'], 'أحمد رضا المكاوي');
    expect(profile?['email'], 'ahmed.reda.elmekawy@gmail.com');
    expect(profile?['phone'], '01094597301');
  });

  testWidgets('sign-in link, back and terms keep their flows', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester);
    await tester.tap(find.text('تسجيل الدخول'));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);

    await pumpSignUp(tester);
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(find.text('LOGIN'), findsOneWidget);

    await pumpSignUp(tester);
    await tester.tap(find.text('الشروط والأحكام وسياسة الخصوصية'));
    await tester.pumpAndSettle();
    expect(find.text('هذا المستند غير متوفر في التطبيق بعد.'), findsOneWidget);
    await tester.tap(find.text('إغلاق'));
    await tester.pumpAndSettle();
    expect(find.text('هذا المستند غير متوفر في التطبيق بعد.'), findsNothing);
  });

  testWidgets('English copy and LTR back chevron', (WidgetTester tester) async {
    await pumpSignUp(tester, locale: const Locale('en'));

    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Track orders and check out faster'), findsOneWidget);
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Ahmed Reda El-Mekawy'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Mobile number'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Already have an account?'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(
      find.text('By creating an account, you agree to the'),
      findsOneWidget,
    );
    expect(find.text('Terms & Privacy Policy'), findsOneWidget);

    final Finder chevron = find.byIcon(Icons.chevron_left_rounded);
    expect(chevron, findsOneWidget);
    expect(tester.getRect(chevron).center.dx, lessThan(412 / 2));
  });

  testWidgets('large fonts scroll instead of overflowing', (
    WidgetTester tester,
  ) async {
    await pumpSignUp(tester, textScale: 2);

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('الشروط والأحكام وسياسة الخصوصية'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('الشروط والأحكام وسياسة الخصوصية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
