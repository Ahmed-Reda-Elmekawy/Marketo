import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';

/// Product details with the add-to-cart action.
class ProductPage extends StatelessWidget {
  const ProductPage({required this.productId, super.key});

  final String productId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final CatalogCubit catalog = context.read<CatalogCubit>();
    final Product? product = catalog.productById(productId);

    return Scaffold(
      appBar: AppBar(
        title: Text(product?.name(language) ?? l10n.catalog),
        actions: const <Widget>[LanguageToggleButton()],
      ),
      body: product == null
          ? Center(child: Text(l10n.errorGeneric))
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: <Widget>[
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    product.emoji,
                    style: const TextStyle(fontSize: 96),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  product.name(language),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: <Widget>[
                    Text(
                      formatPrice(product.price),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    if (product.hasDiscount) ...<Widget>[
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        formatPrice(product.oldPrice!),
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    const Icon(Icons.star, size: 18, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text('${product.rating}'),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      product.unit(language),
                      style: const TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                const Divider(height: AppSpacing.xl),
                Text(
                  l10n.description,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  product.description(language),
                  style: const TextStyle(height: 1.6),
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton.icon(
                  onPressed: () {
                    context.read<CartCubit>().add(product);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(l10n.addToCart)),
                    );
                  },
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(l10n.addToCart),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton(
                  onPressed: () => context.push(AppRoutes.cart),
                  child: Text(l10n.goToCart),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  l10n.relatedProducts,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                for (final Product related in catalog.relatedTo(product))
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Text(
                      related.emoji,
                      style: const TextStyle(fontSize: 28),
                    ),
                    title: Text(related.name(language)),
                    subtitle: Text(formatPrice(related.price)),
                    onTap: () =>
                        context.push(AppRoutes.productPath(related.id)),
                  ),
              ],
            ),
    );
  }
}
