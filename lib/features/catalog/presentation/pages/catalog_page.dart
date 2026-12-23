import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_skeleton.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/category_chip.dart';
import '../widgets/product_card.dart';

/// Home tab: search, category row and the product grid.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final TextEditingController _searchController = TextEditingController();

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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md,
                  AppSpacing.md,
                  AppSpacing.sm,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.appTitle,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const LanguageToggleButton(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: TextField(
                  controller: _searchController,
                  onChanged: context.read<CatalogCubit>().search,
                  decoration: InputDecoration(
                    hintText: l10n.search,
                    prefixIcon: const Icon(Icons.search, color: AppColors.muted),
                    suffixIcon: state.query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              _searchController.clear();
                              context.read<CatalogCubit>().search('');
                            },
                          ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  children: <Widget>[
                    CategoryChip(
                      label: l10n.all,
                      icon: Icons.apps,
                      selected: state.selectedCategoryId == null,
                      onTap: () =>
                          context.read<CatalogCubit>().selectCategory(null),
                    ),
                    for (final Category category in state.categories)
                      CategoryChip(
                        label: category.name(language),
                        icon: _iconFor(category.id),
                        selected: state.selectedCategoryId == category.id,
                        onTap: () => context
                            .read<CatalogCubit>()
                            .selectCategory(category.id),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(child: _body(context, state, l10n, language)),
            ],
          );
        },
      ),
    );
  }

  Widget _body(
    BuildContext context,
    CatalogState state,
    AppLocalizations l10n,
    String language,
  ) {
    if (state.status == CatalogStatus.loading) {
      return const ProductGridSkeleton();
    }
    if (state.status == CatalogStatus.error) {
      return ErrorState(
        message: AppError(state.errorKind ?? AppErrorKind.unknown)
            .message(l10n),
        retryLabel: l10n.retry,
        onRetry: () => context.read<CatalogCubit>().loadCatalog(),
      );
    }

    final List<Product> products = state.visibleProducts;
    if (products.isEmpty) {
      return EmptyState(
        icon: Icons.search_off,
        title: l10n.searchEmpty,
        message: l10n.searchEmptyBody,
        actionLabel: l10n.all,
        onAction: () {
          _searchController.clear();
          context.read<CatalogCubit>().search('');
          context.read<CatalogCubit>().selectCategory(null);
        },
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.lg,
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        childAspectRatio: 0.56,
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

  IconData _iconFor(String categoryId) {
    switch (categoryId) {
      case 'electronics':
        return Icons.devices_other;
      case 'home':
        return Icons.chair_outlined;
      case 'beauty':
        return Icons.spa_outlined;
      case 'sports':
        return Icons.fitness_center;
      default:
        return Icons.category_outlined;
    }
  }
}
