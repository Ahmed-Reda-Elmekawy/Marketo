import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/product/presentation/pages/product_page.dart';
import 'app_routes.dart';

/// Application router. A single instance is created at startup.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.catalog,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.catalog,
        builder: (BuildContext context, GoRouterState state) =>
            const CatalogPage(),
      ),
      GoRoute(
        path: '${AppRoutes.product}/:id',
        builder: (BuildContext context, GoRouterState state) =>
            ProductPage(productId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (BuildContext context, GoRouterState state) => const CartPage(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (BuildContext context, GoRouterState state) =>
            const CheckoutPage(),
      ),
    ],
  );
}
