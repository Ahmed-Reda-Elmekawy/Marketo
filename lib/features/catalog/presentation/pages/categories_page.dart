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
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../domain/entities/category.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';

/// Categories tab (frame 18): every catalogue category as a tile with its
/// real product count, searchable in place.
class CategoriesPage extends StatefulWidget {
  const CategoriesPage({super.key});

  @override
  State<CategoriesPage> createState() => _CategoriesPageState();
}

class _CategoriesPageState extends State<CategoriesPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          final String needle = _query.trim().toLowerCase();
          final List<Category> categories = state.categories.where((Category c) {
            if (needle.isEmpty) {
              return true;
            }
            return c.nameEn.toLowerCase().contains(needle) ||
                c.nameAr.toLowerCase().contains(needle);
          }).toList(growable: false);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  8,
                  AppSpacing.xl,
                  6,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.t('categories.01'),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ),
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
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                child: SizedBox(
                  height: 48,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (String value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: l10n.t('categories.02'),
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 20,
                        color: AppColors.muted,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(Icons.close, size: 18),
                            ),
                    ),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SectionHeader(
                title: l10n.t('categories.03'),
                actionLabel: l10n.categoriesCount(state.categories.length),
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _body(context, state, categories, l10n, language),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _body(
    BuildContext context,
    CatalogState state,
    List<Category> categories,
    AppLocalizations l10n,
    String language,
  ) {
    if (state.status == CatalogStatus.loading ||
        state.status == CatalogStatus.initial) {
      return const ProductGridSkeleton(itemCount: 6);
    }
    if (state.status == CatalogStatus.error) {
      return ErrorState(
        title: l10n.t('common.errorTitle'),
        message: l10n.t('common.errorBody'),
        retryLabel: l10n.t('common.errorRetry'),
        onRetry: () => context.read<CatalogCubit>().loadCatalog(),
      );
    }
    if (categories.isEmpty) {
      return EmptyState(
        icon: Icons.category_outlined,
        title: l10n.t('categories.03'),
        message: l10n.t('search.noResultsBody'),
        actionLabel: l10n.t('common.clear'),
        onAction: () {
          _searchController.clear();
          setState(() => _query = '');
        },
      );
    }
    return GridView.builder(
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
        mainAxisExtent: 124,
      ),
      itemCount: categories.length,
      itemBuilder: (BuildContext context, int index) {
        final Category category = categories[index];
        return Container(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            border: Border.all(color: AppColors.border.withValues(alpha: 0.7)),
            boxShadow: AppShadows.soft,
          ),
          clipBehavior: Clip.antiAlias,
          child: Material(
            color: AppColors.card,
            child: InkWell(
              onTap: () {
                context.read<CatalogCubit>().selectCategory(category.id);
                context.go(AppRoutes.catalog);
              },
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: AppColors.accentTint,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Icon(
                      _iconFor(category),
                      size: 28,
                      color: AppColors.accent,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      category.name(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    category.productCount == 1
                        ? l10n.t('categories.productCountOne')
                        : l10n.t(
                            'categories.productCount',
                            args: <String, String>{
                              'n': l10n.amount(category.productCount),
                            },
                          ),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  IconData _iconFor(Category category) {
    final String id = '${category.id} ${category.nameEn}'.toLowerCase();
    if (id.contains('electronic')) {
      return Icons.devices_other_rounded;
    }
    if (id.contains('home')) {
      return Icons.chair_outlined;
    }
    if (id.contains('beauty') || id.contains('health')) {
      return Icons.spa_outlined;
    }
    if (id.contains('cloth') || id.contains('fashion')) {
      return Icons.checkroom_outlined;
    }
    if (id.contains('entertainment')) {
      return Icons.sports_esports_outlined;
    }
    if (id.contains('uncategor')) {
      return Icons.category_outlined;
    }
    return Icons.grid_view_rounded;
  }
}
