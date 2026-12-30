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
import 'package:marketo/features/account/domain/entities/user_profile.dart';
import 'package:marketo/features/account/presentation/cubit/account_cubit.dart';
import 'package:marketo/features/auth/presentation/pages/sign_in_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Behavior coverage for the approved login screen (wordmark only):
/// copy in both languages, back-button geometry and direction,
/// validation, the email success check, the password eye, disabled /
/// loading / error / success states against the local account, and
/// guest / forgot / create-account navigation.
void main() {
  setUpAll(loadAppFonts);

  Future<void> seedAccount({required bool exists}) async {
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);
    if (exists) {
      await LocalStore.instance.setJson(
        StoreKeys.profile,
        UserProfile(
          name: 'Ahmed',
          email: 'ahmed@example.com',
          phone: '01012345678',
          passwordHash: AccountCubit.hashPassword('password123'),
        ).toJson(),
      );
    } else {
      await LocalStore.instance.setString(StoreKeys.profile, '');
    }
  }

  Future<void> pumpSignIn(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Brightness brightness = Brightness.dark,
    bool withAccount = false,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    AppColors.applyBrightness(brightness);
    await seedAccount(exists: withAccount);

    GoRoute placeholder(String path, String label) => GoRoute(
      path: path,
      builder: (BuildContext context, GoRouterState state) =>
          Scaffold(body: Center(child: Text(label))),
    );

    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.signIn,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.signIn,
          builder: (BuildContext context, GoRouterState state) =>
              const SignInPage(),
        ),
        placeholder(AppRoutes.catalog, 'HOME'),
        placeholder(AppRoutes.onboarding, 'ONBOARDING'),
        placeholder(AppRoutes.forgotPassword, 'FORGOT'),
        placeholder(AppRoutes.createAccount, 'CREATE'),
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

  Finder emailField() => find.byType(TextField).first;
  Finder passwordField() => find.byType(TextField).last;
  Finder primaryButton() => find.byType(FilledButton);

  testWidgets('Arabic Night shows the approved wordmark-only copy', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester);

    // The brush wordmark alone, at its approved 234 x 94 size.
    expect(tester.getSize(find.byType(Image)), const Size(234, 94));
    expect(find.text('مرحبًا بعودتك'), findsOneWidget);
    expect(
      find.text('سجّل دخولك لمتابعة طلباتك وإتمام مشترياتك'),
      findsOneWidget,
    );
    expect(find.text('البريد الإلكتروني'), findsOneWidget);
    expect(find.text('كلمة المرور'), findsOneWidget);
    expect(find.text('اضغط أيقونة العين لإظهار كلمة المرور'), findsOneWidget);
    expect(find.text('نسيت كلمة المرور؟'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(find.text('المتابعة كزائر'), findsOneWidget);
    expect(find.text('أو'), findsOneWidget);
    expect(find.text('ليس لديك حساب؟'), findsOneWidget);
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);

    // Back button: 48 x 48 at the start edge (right in RTL), chevron
    // pointing right and centered inside the frame.
    final Finder chevron = find.byIcon(Icons.chevron_right_rounded);
    expect(chevron, findsOneWidget);
    final Rect chevronRect = tester.getRect(chevron);
    expect(chevronRect.center.dx, greaterThan(412 / 2));
    expect(chevronRect.center.dy, lessThan(120));

    // Disabled until both fields are valid; no success check yet.
    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNull);
    expect(find.byIcon(Icons.check_rounded), findsNothing);
    expect(tester.getSize(primaryButton()).height, 60);
    expect(tester.getSize(find.byType(OutlinedButton)).height, 60);
  });

  testWidgets('validation, success check and password eye', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester);

    await tester.enterText(emailField(), 'not-an-email');
    await tester.tap(passwordField());
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsOneWidget);
    expect(find.byIcon(Icons.check_rounded), findsNothing);

    await tester.enterText(emailField(), 'ahmed@example.com');
    await tester.pump();
    expect(find.text('أدخل بريدًا إلكترونيًا صحيحًا'), findsNothing);
    expect(find.byIcon(Icons.check_rounded), findsOneWidget);

    await tester.enterText(passwordField(), 'short');
    await tester.tap(emailField());
    await tester.pump();
    expect(find.text('كلمة المرور 8 أحرف على الأقل'), findsOneWidget);
    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNull);

    await tester.enterText(passwordField(), 'password123');
    await tester.pump();
    expect(find.text('كلمة المرور 8 أحرف على الأقل'), findsNothing);
    expect(tester.widget<FilledButton>(primaryButton()).onPressed, isNotNull);

    // Eye toggles obscuring and the helper copy follows.
    expect(tester.widget<TextField>(passwordField()).obscureText, isTrue);
    await tester.tap(find.byIcon(Icons.visibility_outlined));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField()).obscureText, isFalse);
    expect(find.text('اضغط أيقونة العين لإخفاء كلمة المرور'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();
    expect(tester.widget<TextField>(passwordField()).obscureText, isTrue);
  });

  testWidgets('signing in with the stored account goes home', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester, withAccount: true);

    await tester.enterText(emailField(), 'ahmed@example.com');
    await tester.enterText(passwordField(), 'password123');
    await tester.pump();
    await tester.tap(primaryButton());
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(LocalStore.instance.getBool(StoreKeys.signedIn), isTrue);
  });

  testWidgets('wrong password shows the error banner', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester, withAccount: true);

    await tester.enterText(emailField(), 'ahmed@example.com');
    await tester.enterText(passwordField(), 'wrong-password');
    await tester.pump();
    await tester.tap(primaryButton());
    await tester.pumpAndSettle();

    expect(find.text('بيانات الدخول غير صحيحة.'), findsOneWidget);
    expect(find.text('HOME'), findsNothing);
    expect(LocalStore.instance.getBool(StoreKeys.signedIn), isFalse);
  });

  testWidgets('no stored account offers creating one first', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester);

    await tester.enterText(emailField(), 'ahmed@example.com');
    await tester.enterText(passwordField(), 'password123');
    await tester.pump();
    await tester.tap(primaryButton());
    await tester.pumpAndSettle();

    expect(
      find.text('لا يوجد حساب محفوظ على هذا الجهاز. أنشئ حسابًا أولًا.'),
      findsOneWidget,
    );
  });

  testWidgets('guest, forgot, create and back keep their flows', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester);
    await tester.tap(find.text('المتابعة كزائر'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);

    await pumpSignIn(tester);
    await tester.tap(find.text('نسيت كلمة المرور؟'));
    await tester.pumpAndSettle();
    expect(find.text('FORGOT'), findsOneWidget);

    await pumpSignIn(tester);
    await tester.tap(find.text('إنشاء حساب جديد'));
    await tester.pumpAndSettle();
    expect(find.text('CREATE'), findsOneWidget);

    await pumpSignIn(tester);
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(find.text('ONBOARDING'), findsOneWidget);
  });

  testWidgets('English copy and LTR back chevron', (WidgetTester tester) async {
    await pumpSignIn(tester, locale: const Locale('en'));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text('Sign in to track your orders and complete your purchases'),
      findsOneWidget,
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
    expect(find.text('or'), findsOneWidget);
    expect(find.text("Don't have an account?"), findsOneWidget);
    expect(find.text('Create new account'), findsOneWidget);

    final Finder chevron = find.byIcon(Icons.chevron_left_rounded);
    expect(chevron, findsOneWidget);
    expect(tester.getRect(chevron).center.dx, lessThan(412 / 2));
  });

  testWidgets('large fonts scroll instead of overflowing', (
    WidgetTester tester,
  ) async {
    await pumpSignIn(tester, textScale: 2);

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('إنشاء حساب جديد'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
