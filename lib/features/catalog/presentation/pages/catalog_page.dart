import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/product.dart';
import '../cubit/catalog_cubit.dart';
import '../cubit/catalog_state.dart';
import '../widgets/product_card.dart';

/// Entry screen: categories, search and the product grid.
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

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: <Widget>[
          const LanguageToggleButton(),
          BlocBuilder<CartCubit, CartState>(
            builder: (BuildContext context, CartState cart) {
              return Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  IconButton(
                    tooltip: l10n.cart,
                    onPressed: () => context.push(AppRoutes.cart),
                    icon: const Icon(Icons.shopping_bag_outlined),
                  ),
                  if (!cart.isEmpty)
                    Positioned(
                      top: 6,
                      right: 6,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          if (state.status == CatalogStatus.loading) {
            return Center(child: Text(l10n.loading));
          }
          if (state.status == CatalogStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(state.errorMessage ?? l10n.errorGeneric),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed: () => context.read<CatalogCubit>().loadCatalog(),
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            );
          }
          return _buildContent(context, state, l10n);
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    CatalogState state,
    AppLocalizations l10n,
  ) {
    final String language = Localizations.localeOf(context).languageCode;
    final List<Product> products = state.visibleProducts;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: TextField(
            controller: _searchController,
            onChanged: context.read<CatalogCubit>().search,
            decoration: InputDecoration(
              hintText: l10n.search,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            children: <Widget>[
              _categoryChip(context, l10n, l10n.all, null, state),
              for (final Category category in state.categories)
                _categoryChip(
                  context,
                  l10n,
                  category.name(language),
                  category.id,
                  state,
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Text(
            l10n.demoNotice,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: products.isEmpty
              ? Center(child: Text(l10n.emptyCart))
              : GridView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: AppSpacing.md,
                    crossAxisSpacing: AppSpacing.md,
                    childAspectRatio: 0.68,
                  ),
                  itemCount: products.length,
                  itemBuilder: (BuildContext context, int index) {
                    final Product product = products[index];
                    return ProductCard(
                      product: product,
                      onTap: () =>
                          context.push(AppRoutes.productPath(product.id)),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _categoryChip(
    BuildContext context,
    AppLocalizations l10n,
    String label,
    String? categoryId,
    CatalogState state,
  ) {
    final bool selected = state.selectedCategoryId == categoryId;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) =>
            context.read<CatalogCubit>().selectCategory(categoryId),
      ),
    );
  }
}
