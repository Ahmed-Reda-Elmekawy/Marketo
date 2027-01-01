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
import 'package:marketo/core/theme/design_tokens.dart';
import 'package:marketo/features/account/domain/entities/order_record.dart';
import 'package:marketo/features/account/presentation/cubit/account_cubit.dart';
import 'package:marketo/features/auth/presentation/pages/code_sent_page.dart';
import 'package:marketo/features/auth/presentation/pages/confirm_password_page.dart';
import 'package:marketo/features/auth/presentation/pages/password_changed_page.dart';
import 'package:marketo/features/auth/presentation/pages/verify_phone_page.dart';
import 'package:marketo/features/auth/presentation/widgets/auth_chrome.dart';
import 'package:marketo/features/checkout/presentation/pages/success_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// The account and order confirmation screens carry the same
/// wordmark-only brand moment as the other auth screens: the brush
/// MARKETO wordmark alone at 168 x 68, centered near the top, white
/// at night and navy in daylight, in Arabic and English alike.
void main() {
  setUpAll(loadAppFonts);

  const String email = 'ahmed.reda.elmekawy@gmail.com';

  OrderRecord order() => OrderRecord(
    id: 'order-1',
    orderNumber: 'S00017',
    createdAt: DateTime(2027, 1, 1, 12),
    lines: const <OrderLine>[
      OrderLine(
        productId: 'fk88',
        nameAr: 'FK88',
        nameEn: 'FK88',
        imageUrl: '',
        quantity: 1,
        unitPrice: 1025,
      ),
    ],
    subtotal: 1025,
    shipping: 0,
    total: 1025,
    addressText: 'Nasr City',
    addressCity: 'Cairo',
    customerName: 'Ahmed Reda El-Mekawy',
    phone: '01094597301',
  );

  Future<void> pumpPage(
    WidgetTester tester, {
    required String initialLocation,
    required Locale locale,
    required Brightness brightness,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    AppColors.applyBrightness(brightness);
    await LocalStore.instance.setString(StoreKeys.profile, '');
    await LocalStore.instance.setBool(StoreKeys.signedIn, false);

    final AccountCubit account = AccountCubit();
    await account.createAccount(
      name: 'Ahmed Reda El-Mekawy',
      phone: '01094597301',
      email: email,
      password: 'TestPass1!',
    );
    account.issueVerificationCode('01094597301');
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
          path: AppRoutes.verifyPhone,
          builder: (BuildContext context, GoRouterState state) =>
              const VerifyPhonePage(target: '01094597301'),
        ),
        GoRoute(
          path: AppRoutes.codeSent,
          builder: (BuildContext context, GoRouterState state) =>
              const CodeSentPage(target: email),
        ),
        GoRoute(
          path: AppRoutes.confirmPassword,
          builder: (BuildContext context, GoRouterState state) =>
              const ConfirmPasswordPage(),
        ),
        GoRoute(
          path: AppRoutes.passwordChanged,
          builder: (BuildContext context, GoRouterState state) =>
              const PasswordChangedPage(),
        ),
        GoRoute(
          path: AppRoutes.success,
          builder: (BuildContext context, GoRouterState state) =>
              SuccessPage(order: order()),
        ),
        placeholder(AppRoutes.catalog, 'HOME'),
        placeholder(AppRoutes.signIn, 'LOGIN'),
        placeholder(AppRoutes.forgotPassword, 'FORGOT'),
        placeholder(AppRoutes.resetOtp, 'RESET OTP'),
        placeholder(AppRoutes.newPassword, 'NEW PASSWORD'),
        placeholder(AppRoutes.createAccount, 'SIGN UP'),
        placeholder(AppRoutes.orderTracking, 'TRACKING'),
        GoRoute(
          path: '${AppRoutes.orderTracking}/:id',
          builder: (BuildContext context, GoRouterState state) =>
              const Scaffold(body: Center(child: Text('TRACKING'))),
        ),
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
        ),
      ),
    );
    await tester.pump();
  }

  const Map<String, String> pages = <String, String>{
    'verify phone': AppRoutes.verifyPhone,
    'code sent': AppRoutes.codeSent,
    'confirm password': AppRoutes.confirmPassword,
    'password changed': AppRoutes.passwordChanged,
    'order success': AppRoutes.success,
  };

  for (final MapEntry<String, String> page in pages.entries) {
    for (final Locale locale in const <Locale>[Locale('ar'), Locale('en')]) {
      for (final Brightness brightness in Brightness.values) {
        final String mode =
            '${locale.languageCode} '
            '${brightness == Brightness.dark ? 'night' : 'daylight'}';
        testWidgets('${page.key} shows the centered wordmark ($mode)', (
          WidgetTester tester,
        ) async {
          await pumpPage(
            tester,
            initialLocation: page.value,
            locale: locale,
            brightness: brightness,
          );

          expect(tester.takeException(), isNull);
          expect(find.byType(AuthWordmark), findsOneWidget);
          final Finder image = find.descendant(
            of: find.byType(AuthWordmark),
            matching: find.byType(Image),
          );
          expect(tester.getSize(image), const Size(168, 68));
          // Centered horizontally on the 412-wide frame, near the top
          // and clear of the back bar.
          final Offset center = tester.getCenter(image);
          expect(center.dx, closeTo(206, 1));
          expect(tester.getTopLeft(image).dy, lessThan(160));
          final AssetImage provider =
              tester.widget<Image>(image).image as AssetImage;
          expect(provider.assetName, BrandAssets.wordmarkFor(brightness));
        });
      }
    }
  }
}
