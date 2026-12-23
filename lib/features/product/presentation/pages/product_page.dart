import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';

/// Product details with a quantity stepper and a sticky add-to-cart bar.
class ProductPage extends StatefulWidget {
  const ProductPage({required this.productId, super.key});

  final String productId;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final CatalogCubit catalog = context.read<CatalogCubit>();
    final Product? product = catalog.productById(widget.productId);

    if (product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(l10n.errorGeneric)),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(product.name(language))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xl),
        children: <Widget>[
          Hero(
            tag: 'product-${product.id}',
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                color: AppColors.soft,
                child: product.imageAsset.isEmpty
                    ? Center(
                        child: Text(
                          product.emoji,
                          style: const TextStyle(fontSize: 96),
                        ),
                      )
                    : Image.asset(product.imageAsset, fit: BoxFit.cover),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name(language),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                PriceTag(
                  price: product.price,
                  oldPrice: product.oldPrice,
                  size: 22,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: <Widget>[
                    const Icon(Icons.star, size: 18, color: AppColors.accent),
                    const SizedBox(width: 4),
                    Text('${product.rating}'),
                    if (product.unit(language).isNotEmpty) ...<Widget>[
                      const SizedBox(width: AppSpacing.md),
                      Text(
                        product.unit(language),
                        style: const TextStyle(color: AppColors.muted),
                      ),
                    ],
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
                  style: const TextStyle(height: 1.7),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    Text(
                      l10n.quantity,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const Spacer(),
                    QuantityStepper(
                      value: _quantity,
                      onIncrement: () => setState(() => _quantity++),
                      onDecrement: () {
                        if (_quantity > 1) {
                          setState(() => _quantity--);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.relatedProducts,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          for (final Product related in catalog.relatedTo(product))
            ListTile(
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.soft,
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                ),
                clipBehavior: Clip.antiAlias,
                child: related.imageAsset.isEmpty
                    ? Center(child: Text(related.emoji))
                    : Image.asset(related.imageAsset, fit: BoxFit.cover),
              ),
              title: Text(related.name(language)),
              subtitle: PriceTag(price: related.price),
              onTap: () => context.push(AppRoutes.productPath(related.id)),
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(
            color: AppColors.card,
            border: Border(top: BorderSide(color: AppColors.border)),
          ),
          child: PrimaryButton(
            label: l10n.addToCart,
            icon: Icons.add_shopping_cart,
            accent: true,
            onPressed: () {
              context.read<CartCubit>().add(product, quantity: _quantity);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.addedToCart)),
              );
            },
          ),
        ),
      ),
    );
  }
}
