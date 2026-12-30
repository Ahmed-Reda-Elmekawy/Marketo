import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:marketo/core/data/local_store.dart';
import 'package:marketo/core/routing/app_routes.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/app_theme.dart';
import 'package:marketo/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers/load_app_fonts.dart';

/// Behavior coverage for the approved three-step onboarding guide:
/// copy in both languages, Skip from the first step, Next through the
/// steps, Android Back to the previous step, local completion storage
/// and large-font scrolling without overflow.
void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpOnboarding(
    WidgetTester tester, {
    Locale locale = const Locale('ar'),
    Brightness brightness = Brightness.dark,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    AppColors.applyBrightness(brightness);
    await LocalStore.instance.setBool(StoreKeys.onboardingSeen, false);

    final GoRouter router = GoRouter(
      initialLocation: AppRoutes.onboarding,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (BuildContext context, GoRouterState state) =>
              const OnboardingPage(),
        ),
        GoRoute(
          path: AppRoutes.catalog,
          builder: (BuildContext context, GoRouterState state) =>
              const Scaffold(body: Center(child: Text('HOME'))),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MaterialApp.router(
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
    );
    await tester.pump();
  }

  int amberSegments(WidgetTester tester) {
    return tester
        .widgetList<AnimatedContainer>(find.byType(AnimatedContainer))
        .where((AnimatedContainer segment) {
          final BoxDecoration? decoration =
              segment.decoration as BoxDecoration?;
          return decoration?.color == AppColors.tokens.actionAmber;
        })
        .length;
  }

  testWidgets('Arabic Night step 1 shows the approved guide copy', (
    WidgetTester tester,
  ) async {
    await pumpOnboarding(tester);

    expect(find.text('تخطّي'), findsOneWidget);
    expect(find.text('1 من 3'), findsOneWidget);
    expect(find.text('ابحث عن منتج…'), findsOneWidget);
    expect(find.text('دوّر على اللي محتاجه'), findsOneWidget);
    expect(
      find.text(
        'ابحث بالاسم أو اتصفح الأقسام، وهتلاقي احتياجات البيت والصحة '
        'والإلكترونيات في مكان واحد.',
      ),
      findsOneWidget,
    );
    expect(find.text('إلكترونيات'), findsOneWidget);
    expect(find.text('المنزل'), findsOneWidget);
    expect(find.text('صحة وجمال'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    expect(amberSegments(tester), 1);

    // The primary button keeps its approved 60 dp height and the
    // photo its 364 x 372 frame on the reference width.
    expect(tester.getSize(find.byType(FilledButton)).height, 60);
    expect(tester.getSize(find.byType(Image)), const Size(364, 372));
  });

  testWidgets('Next walks the three steps and Start shopping finishes', (
    WidgetTester tester,
  ) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('2 من 3'), findsOneWidget);
    expect(find.text('تفاصيل المنتج'), findsOneWidget);
    expect(find.text('اعرف التفاصيل قبل ما تطلب'), findsOneWidget);
    expect(find.text('صور واضحة'), findsOneWidget);
    expect(find.text('مواصفات كاملة'), findsOneWidget);
    expect(find.text('سعر ظاهر'), findsOneWidget);
    expect(amberSegments(tester), 2);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('3 من 3'), findsOneWidget);
    expect(find.text('سلتك جاهزة للمراجعة'), findsOneWidget);
    expect(find.text('راجع سلتك قبل الطلب'), findsOneWidget);
    expect(
      find.text(
        'عدّل الكمية وراجع طلبك على مهلك، وادفع كاش لما يوصلك — '
        'بنوصل لكل المحافظات.',
      ),
      findsOneWidget,
    );
    expect(find.text('تعديل الكمية'), findsOneWidget);
    expect(find.text('مراجعة الطلب'), findsOneWidget);
    expect(find.text('دفع عند الاستلام'), findsOneWidget);
    expect(amberSegments(tester), 3);

    await tester.tap(find.text('ابدأ التسوّق'));
    await tester.pumpAndSettle();
    expect(find.text('HOME'), findsOneWidget);
    expect(LocalStore.instance.getBool(StoreKeys.onboardingSeen), isTrue);
  });

  testWidgets('Skip from the first step finishes and stores completion', (
    WidgetTester tester,
  ) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('تخطّي'));
    await tester.pumpAndSettle();

    expect(find.text('HOME'), findsOneWidget);
    expect(LocalStore.instance.getBool(StoreKeys.onboardingSeen), isTrue);
  });

  testWidgets('Android Back returns to the previous step', (
    WidgetTester tester,
  ) async {
    await pumpOnboarding(tester);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();
    expect(find.text('2 من 3'), findsOneWidget);

    final NavigatorState navigator = tester.state<NavigatorState>(
      find.byType(Navigator),
    );
    await navigator.maybePop();
    await tester.pumpAndSettle();
    expect(find.text('1 من 3'), findsOneWidget);
    expect(find.text('دوّر على اللي محتاجه'), findsOneWidget);
    expect(LocalStore.instance.getBool(StoreKeys.onboardingSeen), isFalse);
  });

  testWidgets('English copy matches the approved frames', (
    WidgetTester tester,
  ) async {
    await pumpOnboarding(tester, locale: const Locale('en'));

    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('Search for a product…'), findsOneWidget);
    expect(find.text('Find what you need'), findsOneWidget);
    expect(find.text('Electronics'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Health & Beauty'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('2 of 3'), findsOneWidget);
    expect(find.text('Product details'), findsOneWidget);
    expect(find.text('See the details first'), findsOneWidget);
    expect(find.text('Clear photos'), findsOneWidget);
    expect(find.text('Full specs'), findsOneWidget);
    expect(find.text('Price shown'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3'), findsOneWidget);
    expect(find.text('Your basket is ready to review'), findsOneWidget);
    expect(find.text('Check your basket'), findsOneWidget);
    expect(find.text('Edit quantity'), findsOneWidget);
    expect(find.text('Review order'), findsOneWidget);
    expect(find.text('Cash on delivery'), findsOneWidget);
    expect(find.text('Start shopping'), findsOneWidget);
  });

  testWidgets('large fonts scroll instead of overflowing', (
    WidgetTester tester,
  ) async {
    await pumpOnboarding(tester, textScale: 2);

    expect(find.byType(SingleChildScrollView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('التالي'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('التالي'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
