import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart';

import '../core/config/app_config.dart';
import '../core/network/api_client.dart';
import '../core/routing/app_router.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_theme.dart';
import '../core/theme/theme_cubit.dart';
import '../features/account/presentation/cubit/account_cubit.dart';
import '../features/cart/presentation/cubit/cart_cubit.dart';
import '../features/catalog/data/datasources/api_catalog_data_source.dart';
import '../features/catalog/data/datasources/bundled_catalog_data_source.dart';
import '../features/catalog/data/datasources/demo_catalog_data_source.dart';
import '../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../features/catalog/domain/repositories/catalog_repository.dart';
import '../features/catalog/presentation/cubit/catalog_cubit.dart';
import '../features/checkout/data/api_order_data_source.dart';
import '../features/checkout/data/order_repository_impl.dart';
import '../features/checkout/domain/order_repository.dart';
import '../features/favourites/presentation/cubit/favourites_cubit.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_cubit.dart';

class MarketoApp extends StatefulWidget {
  const MarketoApp({this.catalogRepository, this.orderRepository, super.key});

  /// Optional overrides used by the widget tests; production builds leave them
  /// null and the app wires the real data sources.
  final CatalogRepository? catalogRepository;
  final OrderRepository? orderRepository;

  @override
  State<MarketoApp> createState() => _MarketoAppState();
}

class _MarketoAppState extends State<MarketoApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    // ThemeMode.system must follow the OS switch immediately, on the
    // screen already open, without waiting for a navigation rebuild.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final ApiClient? apiClient = AppConfig.hasApi
        ? ApiClient(baseUrl: AppConfig.apiBaseUrl)
        : null;

    final CatalogRepository catalog =
        widget.catalogRepository ??
        CatalogRepositoryImpl(
          demoDataSource: const DemoCatalogDataSource(),
          bundledDataSource: BundledCatalogDataSource(),
          remoteDataSource: apiClient == null
              ? null
              : ApiCatalogDataSource(client: apiClient),
        );

    final OrderRepository orders =
        widget.orderRepository ??
        OrderRepositoryImpl(
          remote: apiClient == null
              ? null
              : ApiOrderDataSource(client: apiClient),
        );

    return RepositoryProvider<OrderRepository>.value(
      value: orders,
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
          BlocProvider<CatalogCubit>(
            create: (_) => CatalogCubit(catalog)..loadCatalog(),
          ),
          BlocProvider<CartCubit>(create: (_) => CartCubit()),
          BlocProvider<FavouritesCubit>(create: (_) => FavouritesCubit()),
          BlocProvider<AccountCubit>(create: (_) => AccountCubit()),
        ],
        child: BlocBuilder<LocaleCubit, Locale>(
          builder: (BuildContext context, Locale locale) {
            return BlocBuilder<ThemeCubit, ThemeMode>(
              builder: (BuildContext context, ThemeMode mode) {
                final Brightness platform = MediaQuery.platformBrightnessOf(
                  context,
                );
                final Brightness effective = switch (mode) {
                  ThemeMode.dark => Brightness.dark,
                  ThemeMode.light => Brightness.light,
                  ThemeMode.system => platform,
                };
                AppColors.applyBrightness(effective);
                return MaterialApp.router(
                  title: 'Marketo',
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.light(locale),
                  darkTheme: AppTheme.dark(locale),
                  themeMode: mode,
                  // Apply the chosen appearance in the same frame instead
                  // of cross-fading theme colors over 200ms.
                  themeAnimationDuration: Duration.zero,
                  locale: locale,
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      const <LocalizationsDelegate<dynamic>>[
                        AppLocalizations.delegate,
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                      ],
                  routerConfig: AppRouter.router,
                );
              },
            );
          },
        ),
      ),
    );
  }
}
