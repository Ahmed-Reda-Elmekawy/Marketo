import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_shell.dart';
import '../../features/account/presentation/pages/account_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/catalog/presentation/pages/categories_page.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/checkout/presentation/pages/success_page.dart';
import '../../features/product/presentation/pages/product_page.dart';
import 'app_routes.dart';

/// Application router. A single instance is created at startup.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.catalog,
    routes: <RouteBase>[
      ShellRoute(
        builder: (
          BuildContext context,
          GoRouterState state,
          Widget child,
        ) =>
            AppShell(location: state.uri.path, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.catalog,
            builder: (BuildContext context, GoRouterState state) =>
                const CatalogPage(),
          ),
          GoRoute(
            path: AppRoutes.categories,
            builder: (BuildContext context, GoRouterState state) =>
                const CategoriesPage(),
          ),
          GoRoute(
            path: AppRoutes.cart,
            builder: (BuildContext context, GoRouterState state) =>
                const CartPage(),
          ),
          GoRoute(
            path: AppRoutes.account,
            builder: (BuildContext context, GoRouterState state) =>
                const AccountPage(),
          ),
        ],
      ),
      GoRoute(
        path: '${AppRoutes.product}/:id',
        builder: (BuildContext context, GoRouterState state) =>
            ProductPage(productId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (BuildContext context, GoRouterState state) =>
            const CheckoutPage(),
      ),
      GoRoute(
        path: AppRoutes.success,
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          return SuccessPage(orderNumber: extra is String ? extra : '');
        },
      ),
    ],
  );
}
