import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../../favourites/presentation/cubit/favourites_cubit.dart';
import '../../domain/entities/product.dart';
import 'product_image.dart';

/// Product tile: square grey image plate with heart and 10% badge, two-line
/// name, compact rating row, price row with struck price and the add control
/// that turns into a stepper once the item is in the cart.
class ProductCard extends StatelessWidget {
  const ProductCard({
    required this.product,
    required this.onTap,
    this.width,
    super.key,
  });

  final Product product;
  final VoidCallback onTap;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final String language = Localizations.localeOf(context).languageCode;
    final bool hasDiscount = product.hasDiscount;

    return Container(
      width: width,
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
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1,
                child: Container(
                  color: AppColors.plate,
                  child: Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Hero(
                          tag: 'product-${product.id}',
                          child: ProductImage(
                            product: product,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      if (hasDiscount)
                        const Positioned(
                          top: 10,
                          right: 10,
                          child: DiscountBadge(),
                        ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: BlocBuilder<FavouritesCubit, List<String>>(
                          builder:
                              (BuildContext context, List<String> favourites) {
                                final bool saved = favourites.contains(
                                  product.id,
                                );
                                return Material(
                                  color: AppColors.card,
                                  shape: const CircleBorder(),
                                  elevation: 0,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () => context
                                        .read<FavouritesCubit>()
                                        .toggle(product.id),
                                    child: SizedBox(
                                      width: 30,
                                      height: 30,
                                      child: Icon(
                                        saved
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        size: 17,
                                        color: saved
                                            ? AppColors.accent
                                            : AppColors.ink,
                                      ),
                                    ),
                                  ),
                                );
                              },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      SizedBox(
                        height: 32,
                        child: Text(
                          product.name(language),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12.5,
                            height: 1.28,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppColors.star,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            product.rating.toStringAsFixed(1),
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${product.reviews})',
                            textDirection: TextDirection.ltr,
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: PriceTag(
                          price: product.price,
                          oldPrice: product.oldPrice,
                          size: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _CartControl(product: product),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartControl extends StatelessWidget {
  const _CartControl({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      buildWhen: (CartState previous, CartState current) {
        int qty(CartState state) => state.items.fold<int>(
          0,
          (int sum, item) =>
              sum + (item.product.id == product.id ? item.quantity : 0),
        );
        return qty(previous) != qty(current);
      },
      builder: (BuildContext context, CartState cart) {
        final int qty = cart.items.fold<int>(
          0,
          (int sum, item) =>
              sum + (item.product.id == product.id ? item.quantity : 0),
        );
        if (qty == 0) {
          // Simple add icon with no background: an outline cart with a
          // small amber plus. The 48x48 tap target stays invisible and
          // the localized label is kept for screen readers.
          return Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Semantics(
              button: true,
              label: AppLocalizations.of(context).t('home.addToCart'),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.read<CartCubit>().add(product),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 26,
                          color: AppColors.ink,
                        ),
                        PositionedDirectional(
                          top: 4,
                          end: 4,
                          child: Icon(
                            Icons.add_rounded,
                            size: 15,
                            color: AppColors.accentInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        // Added state is unmistakable: a filled success-green cart with
        // a check badge, next to the quantity stepper.
        return SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              ExcludeSemantics(
                child: SizedBox(
                  width: 40,
                  height: 48,
                  child: Stack(
                    alignment: Alignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.shopping_cart_rounded,
                        size: 26,
                        color: AppColors.success,
                      ),
                      PositionedDirectional(
                        top: 5,
                        end: 1,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: AppColors.success,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.card,
                              width: 1.5,
                            ),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            size: 11,
                            color: AppColors.card,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 4),
              QuantityStepper(
                compact: true,
                value: qty,
                onIncrement: () => context.read<CartCubit>().add(product),
                onDecrement: () =>
                    context.read<CartCubit>().decrement(product.id),
              ),
            ],
          ),
        );
      },
    );
  }
}
