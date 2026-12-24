import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/address.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import '../../../account/presentation/cubit/account_state.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../../favourites/presentation/cubit/favourites_cubit.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';

/// Home tab (frame 17): address header, search, weekly banner, category
/// chips and the product grid.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          return ListView(
            padding: EdgeInsets.zero,
            children: <Widget>[
              _Header(l10n: l10n, language: language),
              if (state.offline) ...<Widget>[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4E5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFF2C48B)),
                    ),
                    child: Row(
                      children: <Widget>[
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 16,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            l10n.t('catalog.offline'),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF92400E),
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: _SearchBar(l10n: l10n),
              ),
              const SizedBox(height: 12),
              _OffersStrip(
                products: state.offers,
                l10n: l10n,
                language: language,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 34,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                  ),
                  children: <Widget>[
                    FilterPill(
                      label: l10n.t('home.08'),
                      selected: state.selectedCategoryId == null,
                      onTap: () =>
                          context.read<CatalogCubit>().selectCategory(null),
                    ),
                    const SizedBox(width: 8),
                    for (final Category category in state.categories) ...<Widget>[
                      FilterPill(
                        label: category.name(language),
                        selected: state.selectedCategoryId == category.id,
                        onTap: () => context
                            .read<CatalogCubit>()
                            .selectCategory(category.id),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              SectionHeader(
                title: l10n.t('home.14'),
                actionLabel: l10n.t('home.15'),
                onAction: () => context.go(AppRoutes.categories),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              ),
              const SizedBox(height: 8),
              _Grid(state: state, l10n: l10n, language: language),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.l10n, required this.language});

  final AppLocalizations l10n;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        6,
        AppSpacing.xl,
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: BlocBuilder<AccountCubit, AccountState>(
              builder: (BuildContext context, AccountState account) {
                final Address? address = account.selectedAddress;
                final String line = address == null
                    ? l10n.t('home.defaultShortAddress')
                    : '${address.city(language)}، ${address.governorate(language)}';
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => context.push(AppRoutes.addressesSelect),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.t('home.deliverTo'),
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Flexible(
                              child: Text(
                                line,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              size: 18,
                              color: AppColors.ink,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 8),
          BlocBuilder<FavouritesCubit, List<String>>(
            builder: (BuildContext context, List<String> favourites) {
              return CircleIconButton(
                icon: Icons.favorite_border,
                dot: favourites.isNotEmpty,
                tooltip: l10n.t('favourites.title'),
                onPressed: () => context.push(AppRoutes.favourites),
              );
            },
          ),
          const SizedBox(width: 8),
          CircleIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: l10n.t('notifications.title'),
            onPressed: () => context.push(AppRoutes.notifications),
          ),
          const SizedBox(width: 8),
          BlocBuilder<CartCubit, CartState>(
            builder: (BuildContext context, CartState cart) {
              return CircleIconButton(
                icon: Icons.shopping_cart_outlined,
                badgeCount: cart.isEmpty ? null : cart.itemCount,
                tooltip: l10n.t('cart.title'),
                onPressed: () => context.go(AppRoutes.cart),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radius),
              onTap: () => context.push(AppRoutes.search),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: 14, end: 6),
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.search,
                      size: 20,
                      color: AppColors.muted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.t('home.03'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w500,
                          color: AppColors.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l10n.t('filters.title'),
            onPressed: () => context.push(AppRoutes.filters),
            icon: const Icon(
              Icons.tune_rounded,
              size: 20,
              color: AppColors.inkSoft,
            ),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBanner extends StatelessWidget {
  const _WeeklyBanner();

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      height: 132,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        gradient: const LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: <Color>[AppColors.ink, AppColors.inkSoft],
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            top: -46,
            left: -40,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  l10n.t('home.04'),
                  style: const TextStyle(
                    color: AppColors.accent,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.t('home.05'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.t('home.06'),
                  style: const TextStyle(
                    color: Color(0xFFCBD5E1),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    final CatalogCubit catalog = context.read<CatalogCubit>();
                    for (final Category category in catalog.state.categories) {
                      if (category.nameEn.toLowerCase().contains('electronics') ||
                          category.nameAr.contains('إلكترون')) {
                        catalog.selectCategory(category.id);
                        break;
                      }
                    }
                  },
                  child: Container(
                    height: 28,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      l10n.t('home.07'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OffersStrip extends StatelessWidget {
  const _OffersStrip({
    required this.products,
    required this.l10n,
    required this.language,
  });

  final List<Product> products;
  final AppLocalizations l10n;
  final String language;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SectionHeader(
          title: l10n.t('home.offersTitle'),
          actionLabel: l10n.t('home.15'),
          onAction: () => context.go(AppRoutes.categories),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 214,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            itemCount: products.length,
            separatorBuilder: (BuildContext context, int index) =>
                const SizedBox(width: 10),
            itemBuilder: (BuildContext context, int index) {
              final Product product = products[index];
              final double compare = product.comparePrice ?? product.price;
              final int percent = compare <= 0
                  ? 0
                  : (((compare - product.price) / compare) * 100).round();
              return GestureDetector(
                onTap: () => context.push(AppRoutes.productPath(product.id)),
                child: Container(
                  width: 148,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        height: 108,
                        child: Stack(
                          children: <Widget>[
                            Positioned.fill(
                              child: ProductImage(
                                product: product,
                                fit: BoxFit.cover,
                              ),
                            ),
                            if (percent > 0)
                              PositionedDirectional(
                                top: 6,
                                start: 6,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    '-$percent%',
                                    textDirection: TextDirection.ltr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 8, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              product.name(language),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 4),
                            PriceTag(
                              price: product.price,
                              oldPrice: product.comparePrice,
                              size: 12,
                              showBadge: false,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _Grid extends StatelessWidget {

  const _Grid({
    required this.state,
    required this.l10n,
    required this.language,
  });

  final CatalogState state;
  final AppLocalizations l10n;
  final String language;

  @override
  Widget build(BuildContext context) {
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

    final List<Product> products = state.visibleProducts;
    if (products.isEmpty) {
      final bool searching = state.query.trim().isNotEmpty ||
          state.minPrice != null ||
          state.maxPrice != null;
      return EmptyState(
        icon: searching ? Icons.search_off_rounded : Icons.inventory_2_outlined,
        title: searching
            ? l10n.t('search.noResults', args: <String, String>{
                'q': state.query.trim(),
              })
            : l10n.t('common.errorTitle'),
        message: searching
            ? l10n.t('search.noResultsBody')
            : l10n.t('common.errorBody'),
        actionLabel: searching ? l10n.t('search.clear') : l10n.t('common.retry'),
        onAction: () {
          final CatalogCubit cubit = context.read<CatalogCubit>();
          cubit.clearQuery();
          cubit.clearFilters();
          if (!searching) {
            cubit.loadCatalog();
          }
        },
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xl,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.60,
      ),
      itemCount: products.length,
      itemBuilder: (BuildContext context, int index) {
        final Product product = products[index];
        return ProductCard(
          product: product,
          onTap: () => context.push(AppRoutes.productPath(product.id)),
        );
      },
    );
  }
}
