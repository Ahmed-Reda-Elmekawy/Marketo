import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/routing/app_routes.dart';
import '../core/theme/app_colors.dart';
import '../features/cart/presentation/cubit/cart_cubit.dart';
import '../features/favourites/presentation/cubit/favourites_cubit.dart';
import '../l10n/app_localizations.dart';

/// Bottom navigation shell around the five main tabs: Home, Categories,
/// Favourites, Cart and My account, with count badges and the active marker.
class AppShell extends StatelessWidget {
  const AppShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  static const List<String> _paths = <String>[
    AppRoutes.catalog,
    AppRoutes.categories,
    AppRoutes.favourites,
    AppRoutes.cart,
    AppRoutes.account,
  ];

  int get _index {
    if (location.startsWith(AppRoutes.categories)) {
      return 1;
    }
    if (location.startsWith(AppRoutes.favourites)) {
      return 2;
    }
    if (location.startsWith(AppRoutes.cart)) {
      return 3;
    }
    if (location.startsWith(AppRoutes.account)) {
      return 4;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final List<String> labels = <String>[
      l10n.t('home.20'),
      l10n.t('home.21'),
      l10n.t('favourites.title'),
      l10n.t('home.22'),
      l10n.t('home.23'),
    ];
    final List<IconData> icons = <IconData>[
      Icons.home_outlined,
      Icons.grid_view_outlined,
      Icons.favorite_border_rounded,
      Icons.shopping_cart_outlined,
      Icons.person_outline_rounded,
    ];
    final List<IconData> activeIcons = <IconData>[
      Icons.home_rounded,
      Icons.grid_view_rounded,
      Icons.favorite_rounded,
      Icons.shopping_cart_rounded,
      Icons.person_rounded,
    ];

    return Scaffold(
      body: child,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.card,
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 58,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < 5; i++)
                  Expanded(
                    child: _TabButton(
                      label: labels[i],
                      icon: i == _index ? activeIcons[i] : icons[i],
                      active: i == _index,
                      badgeCount: switch (i) {
                        2 => context.select<FavouritesCubit, int>(
                          (FavouritesCubit cubit) => cubit.state.length,
                        ),
                        3 => context.select<CartCubit, int>(
                          (CartCubit cubit) => cubit.state.isEmpty
                              ? 0
                              : cubit.state.itemCount,
                        ),
                        _ => 0,
                      },
                      onTap: () => context.go(_paths[i]),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.label,
    required this.icon,
    required this.active,
    required this.badgeCount,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Daylight amber on the white bar is washed out, so the active tab
    // uses the darker daylight price amber; Night keeps the bright accent.
    final Color color = active
        ? (AppColors.isDark ? AppColors.accent : AppColors.tokens.price)
        : AppColors.muted;
    Widget iconWidget = Icon(icon, size: 23, color: color);
    if (badgeCount > 0) {
      iconWidget = Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          iconWidget,
          PositionedDirectional(
            top: -5,
            end: -9,
            child: Container(
              constraints: const BoxConstraints(minWidth: 17),
              height: 17,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.card, width: 1.5),
              ),
              child: Text(
                '$badgeCount',
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: AppColors.tokens.onAmber,
                  height: 1,
                ),
              ),
            ),
          ),
        ],
      );
    }
    return Semantics(
      selected: active,
      button: true,
      label: label,
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              iconWidget,
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: active ? color : Colors.transparent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
