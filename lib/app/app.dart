import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/routing/app_router.dart';
import '../core/theme/app_theme.dart';
import '../features/cart/presentation/cubit/cart_cubit.dart';
import '../core/config/app_config.dart';
import '../features/catalog/data/datasources/demo_catalog_data_source.dart';
import '../features/catalog/data/datasources/odoo_catalog_data_source.dart';
import '../features/catalog/data/repositories/catalog_repository_impl.dart';
import '../features/catalog/presentation/cubit/catalog_cubit.dart';
import '../l10n/app_localizations.dart';
import '../l10n/locale_cubit.dart';

class MarketoApp extends StatelessWidget {
  const MarketoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final CatalogRepositoryImpl catalogRepository = CatalogRepositoryImpl(
      demoDataSource: const DemoCatalogDataSource(),
      remoteDataSource: AppConfig.hasOdoo
          ? OdooCatalogDataSource(
              baseUrl: AppConfig.odooBaseUrl,
              database: AppConfig.odooDatabase,
              login: AppConfig.odooLogin,
              password: AppConfig.odooPassword,
            )
          : null,
    );

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<LocaleCubit>(create: (_) => LocaleCubit()),
        BlocProvider<CatalogCubit>(
          create: (_) => CatalogCubit(catalogRepository)..loadCatalog(),
        ),
        BlocProvider<CartCubit>(create: (_) => CartCubit()),
      ],
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (BuildContext context, Locale locale) {
          return MaterialApp.router(
            title: 'Marketo',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: AppRouter.router,
          );
        },
      ),
    );
  }
}
