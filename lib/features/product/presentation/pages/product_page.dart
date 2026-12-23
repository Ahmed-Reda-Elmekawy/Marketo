import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/cubit/catalog_cubit.dart';
import '../../../catalog/presentation/cubit/catalog_state.dart';
import '../../../catalog/presentation/widgets/product_image.dart';

/// Product (frame 20): gallery, name, price, honest optional variant rows,
/// quantity, promises and the sticky add-to-cart bar.
class ProductPage extends StatefulWidget {
  const ProductPage({required this.productId, super.key});

  final String productId;

  @override
  State<ProductPage> createState() => _ProductPageState();
}

class _ProductPageState extends State<ProductPage> {
  int _quantity = 1;
  String _colour = '';
  int _attribute = 0;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return Scaffold(
      body: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (BuildContext context, CatalogState state) {
          if (state.status == CatalogStatus.loading ||
              state.status == CatalogStatus.initial) {
            return const Center(child: CircularProgressIndicator());
          }
          final Product? product =
              context.read<CatalogCubit>().productById(widget.productId);
          if (product == null) {
            return SafeArea(
              child: Column(
                children: <Widget>[
                  const MarketoAppBar(showBack: true),
                  Expanded(
                    child: ErrorState(
                      message: l10n.t('common.errorBody'),
                      retryLabel: l10n.t('common.retry'),
                      onRetry: () => context.go(AppRoutes.catalog),
                    ),
                  ),
                ],
              ),
            );
          }
          final String categoryName = context
                  .read<CatalogCubit>()
                  .categoryById(product.categoryId)
                  ?.name(language) ??
              '';
          final List<String> bullets = product.bullets(language);

          return Stack(
            children: <Widget>[
              CustomScrollView(
                slivers: <Widget>[
                  SliverToBoxAdapter(
                    child: _Gallery(product: product),
                  ),
                  SliverToBoxAdapter(
                    child: Container(
                      transform: Matrix4.translationValues(0, -16, 0),
                      margin: const EdgeInsets.only(bottom: 110),
                      decoration: const BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          if (categoryName.isNotEmpty) ...<Widget>[
                            Text(
                              categoryName,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.accent,
                              ),
                            ),
                            const SizedBox(height: 4),
                          ],
                          Text(
                            product.name(language),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              height: 1.45,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.star_rounded,
                                size: 14,
                                color: AppColors.star,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                product.rating.toStringAsFixed(1),
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '· ${product.reviews}',
                                textDirection: TextDirection.ltr,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.muted,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                l10n.t('common.inStock'),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          PriceTag(
                            price: product.price,
                            oldPrice: product.oldPrice,
                            size: 24,
                            showBadge: product.hasDiscount,
                          ),
                          const SizedBox(height: 14),
                          const Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 14),
                          Text(
                            product.description(language).trim().isEmpty
                                ? l10n.t('product.noDescription')
                                : product.description(language),
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                              height: 1.75,
                            ),
                          ),
                          if (product.colors.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 16),
                            Text(
                              l10n.t('product.colour'),
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                for (final String colour in product.colors)
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _colour = colour),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _colour == colour
                                            ? AppColors.accentTint
                                            : AppColors.card,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: _colour == colour
                                              ? AppColors.accent
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Text(
                                        colour,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                          if (product.attributes.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 16),
                            Row(
                              children: <Widget>[
                                for (int i = 0;
                                    i < product.attributes.length;
                                    i++) ...<Widget>[
                                  if (i > 0) const SizedBox(width: 8),
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () =>
                                          setState(() => _attribute = i),
                                      child: Container(
                                        height: 34,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: _attribute == i
                                              ? AppColors.accentTint
                                              : AppColors.card,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: _attribute == i
                                                ? AppColors.accent
                                                : AppColors.border,
                                          ),
                                        ),
                                        child: Text(
                                          product.attributes[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                          const SizedBox(height: 16),
                          Row(
                            children: <Widget>[
                              Text(
                                l10n.t('product.qty'),
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                              const Spacer(),
                              QuantityStepper(
                                value: _quantity,
                                onIncrement: () =>
                                    setState(() => _quantity++),
                                onDecrement: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                              ),
                            ],
                          ),
                          if (bullets.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 16),
                            for (final String bullet in bullets)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Container(
                                      width: 5,
                                      height: 5,
                                      margin: const EdgeInsets.only(top: 6),
                                      decoration: const BoxDecoration(
                                        color: AppColors.accent,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        bullet,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.inkSoft,
                                          height: 1.6,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          const SizedBox(height: 16),
                          const Divider(height: 1, color: AppColors.border),
                          const SizedBox(height: 14),
                          _PromiseLine(
                            icon: Icons.local_shipping_outlined,
                            text: l10n.t('product.shipping'),
                          ),
                          const SizedBox(height: 8),
                          _PromiseLine(
                            icon: Icons.assignment_return_outlined,
                            text: l10n.t('product.returns'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _StickyBar(
                  product: product,
                  quantity: _quantity,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  const _Gallery({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 262,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[Color(0xFFFFF7F2), Color(0xFFFFEDE3)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Stack(
          children: <Widget>[
            Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Hero(
                  tag: 'product-${product.id}',
                  child: ProductImage(product: product, fit: BoxFit.contain),
                ),
              ),
            ),
            PositionedDirectional(
              top: 8,
              start: 20,
              child: CircleIconButton(
                icon: Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_right
                    : Icons.chevron_left,
                onPressed: () {
                  if (context.canPop()) {
                    context.pop();
                  } else {
                    context.go(AppRoutes.catalog);
                  }
                },
              ),
            ),
            PositionedDirectional(
              top: 8,
              end: 20,
              child: BlocBuilder<CartCubit, CartState>(
                builder: (BuildContext context, CartState cart) {
                  return CircleIconButton(
                    icon: Icons.shopping_cart_outlined,
                    badgeCount: cart.isEmpty ? null : cart.itemCount,
                    onPressed: () => context.go(AppRoutes.cart),
                  );
                },
              ),
            ),
            Positioned(
              bottom: 38,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Container(
                    width: 18,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(width: 5),
                  for (int i = 0; i < 2; i++) ...<Widget>[
                    Container(
                      width: 5,
                      height: 5,
                      decoration: const BoxDecoration(
                        color: Color(0xFFCBD5E1),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (i == 0) const SizedBox(width: 5),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromiseLine extends StatelessWidget {
  const _PromiseLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(icon, size: 16, color: AppColors.muted),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.inkSoft,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _StickyBar extends StatelessWidget {
  const _StickyBar({required this.product, required this.quantity});

  final Product product;
  final int quantity;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    l10n.t('product.total'),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  MoneyText(
                    value: product.price * quantity,
                    size: 18,
                    weight: FontWeight.w800,
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: PrimaryButton(
                  label: l10n.t('product.addToCart'),
                  icon: Icons.add_shopping_cart_rounded,
                  accent: true,
                  onPressed: () {
                    context
                        .read<CartCubit>()
                        .add(product, quantity: quantity);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(l10n.t('product.added'))),
                      );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
