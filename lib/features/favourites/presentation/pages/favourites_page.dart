import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';
import '../../../catalog/presentation/cubit/catalog_state.dart';
import '../../../catalog/presentation/widgets/product_card.dart';
import '../../presentation/cubit/favourites_cubit.dart';

enum _FavouriteFilter { all, under500, onSale }

/// Favourites (frame 24 + empty state frame 25): saved catalogue products in
/// the same card grid as Home.
class FavouritesPage extends StatefulWidget {
  const FavouritesPage({super.key});

  @override
  State<FavouritesPage> createState() => _FavouritesPageState();
}

class _FavouritesPageState extends State<FavouritesPage> {
  _FavouriteFilter _filter = _FavouriteFilter.all;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.catalog);
                }
              },
              title: l10n.t('favourites.title'),
              trailing: BlocBuilder<CatalogCubit, CatalogState>(
                builder: (BuildContext context, CatalogState state) =>
                    BlocBuilder<FavouritesCubit, List<String>>(
                  builder: (
                    BuildContext context,
                    List<String> favourites,
                  ) {
                    final int count = state.products
                        .where((Product p) => favourites.contains(p.id))
                        .length;
                    return Text(
                      count == 1
                          ? l10n.t('favourites.oneItem')
                          : l10n.t('favourites.itemCount', args: <String, String>{
                              'n': l10n.amount(count),
                            }),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.muted,
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 34,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: <Widget>[
                  FilterPill(
                    label: l10n.t('favourites.03'),
                    selected: _filter == _FavouriteFilter.all,
                    onTap: () => setState(() => _filter = _FavouriteFilter.all),
                  ),
                  const SizedBox(width: 8),
                  FilterPill(
                    label: l10n.t('favourites.04'),
                    selected: _filter == _FavouriteFilter.under500,
                    onTap: () =>
                        setState(() => _filter = _FavouriteFilter.under500),
                  ),
                  const SizedBox(width: 8),
                  FilterPill(
                    label: l10n.t('favourites.05'),
                    selected: _filter == _FavouriteFilter.onSale,
                    onTap: () =>
                        setState(() => _filter = _FavouriteFilter.onSale),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: BlocBuilder<CatalogCubit, CatalogState>(
                builder: (BuildContext context, CatalogState state) {
                  if (state.status == CatalogStatus.loading ||
                      state.status == CatalogStatus.initial) {
                    return const ProductGridSkeleton();
                  }
                  if (state.status == CatalogStatus.error) {
                    return ErrorState(
                      title: l10n.t('common.errorTitle'),
                      message: l10n.t('common.errorBody'),
                      retryLabel: l10n.t('common.errorRetry'),
                      onRetry: () => context.read<CatalogCubit>().loadCatalog(),
                    );
                  }
                  return BlocBuilder<FavouritesCubit, List<String>>(
                    builder: (
                      BuildContext context,
                      List<String> favourites,
                    ) {
                      final List<Product> saved = state.products
                          .where(
                            (Product p) => favourites.contains(p.id),
                          )
                          .where((Product p) {
                        switch (_filter) {
                          case _FavouriteFilter.all:
                            return true;
                          case _FavouriteFilter.under500:
                            return p.price < 500;
                          case _FavouriteFilter.onSale:
                            return p.hasDiscount;
                        }
                      }).toList(growable: false);

                      if (saved.isEmpty) {
                        return EmptyState(
                          icon: Icons.favorite_border_rounded,
                          title: l10n.t('favourites.empty'),
                          message: l10n.t('favourites.emptyBody'),
                          actionLabel: l10n.t('favourites.shopNow'),
                          onAction: () => context.go(AppRoutes.catalog),
                        );
                      }
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: AppSpacing.md,
                          crossAxisSpacing: AppSpacing.md,
                          childAspectRatio: 0.60,
                        ),
                        itemCount: saved.length,
                        itemBuilder: (BuildContext context, int index) {
                          final Product product = saved[index];
                          return ProductCard(
                            product: product,
                            onTap: () => context.push(
                              AppRoutes.productPath(product.id),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
