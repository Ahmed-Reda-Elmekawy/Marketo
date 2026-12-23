import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/routing/app_routes.dart';
import '../core/theme/app_colors.dart';
import '../features/cart/presentation/cubit/cart_cubit.dart';
import '../features/cart/presentation/cubit/cart_state.dart';
import '../l10n/app_localizations.dart';

/// Bottom navigation shell around the four main tabs.
class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const List<String> _paths = <String>[
    AppRoutes.catalog,
    AppRoutes.categories,
    AppRoutes.cart,
    AppRoutes.account,
  ];

  int get _index {
    if (location.startsWith(AppRoutes.categories)) {
      return 1;
    }
    if (location.startsWith(AppRoutes.cart)) {
      return 2;
    }
    if (location.startsWith(AppRoutes.account)) {
      return 3;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          backgroundColor: AppColors.card,
          indicatorColor: AppColors.soft,
          onDestinationSelected: (int index) => context.go(_paths[index]),
          destinations: <Widget>[
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: l10n.home,
            ),
            NavigationDestination(
              icon: const Icon(Icons.grid_view_outlined),
              selectedIcon: const Icon(Icons.grid_view),
              label: l10n.categories,
            ),
            NavigationDestination(
              icon: BlocBuilder<CartCubit, CartState>(
                builder: (BuildContext context, CartState cart) {
                  return Badge(
                    isLabelVisible: !cart.isEmpty,
                    backgroundColor: AppColors.accent,
                    label: Text('${cart.itemCount}'),
                    child: const Icon(Icons.shopping_bag_outlined),
                  );
                },
              ),
              selectedIcon: const Icon(Icons.shopping_bag),
              label: l10n.cart,
            ),
            NavigationDestination(
              icon: const Icon(Icons.person_outline),
              selectedIcon: const Icon(Icons.person),
              label: l10n.account,
            ),
          ],
        ),
      ),
    );
  }
}
