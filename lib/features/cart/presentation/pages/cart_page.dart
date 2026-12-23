import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/language_toggle_button.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/widgets/product_image.dart';
import '../../../coupons/presentation/cubit/coupon_cubit.dart';
import '../../../coupons/presentation/cubit/coupon_state.dart';
import '../../../coupons/presentation/widgets/coupon_field.dart';
import '../../domain/entities/cart_item.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

/// Cart tab: items with a thumbnail, a quantity stepper, the totals and the
/// checkout action.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState cart) {
          if (cart.isEmpty) {
            return EmptyState(
              icon: Icons.shopping_bag_outlined,
              title: l10n.emptyCart,
              message: l10n.emptyCartBody,
              actionLabel: l10n.continueShopping,
              onAction: () => context.go(AppRoutes.catalog),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.cart,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const LanguageToggleButton(),
                    TextButton(
                      onPressed: () => context.read<CartCubit>().clear(),
                      child: Text(l10n.clearCart),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                  ),
                  itemCount: cart.items.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (BuildContext context, int index) {
                    final CartItem item = cart.items[index];
                    final Product product = item.product;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        child: Row(
                          children: <Widget>[
                            ClipRRect(
                              borderRadius:
                                  BorderRadius.circular(AppSpacing.radius),
                              child: SizedBox(
                                width: 72,
                                height: 72,
                                child: ProductImage(product: product),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    product.name(language),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    formatPrice(item.lineTotal, currency: l10n.currency),
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  QuantityStepper(
                                    compact: true,
                                    value: item.quantity,
                                    onIncrement: () => context
                                        .read<CartCubit>()
                                        .increment(product.id),
                                    onDecrement: () => context
                                        .read<CartCubit>()
                                        .decrement(product.id),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: l10n.remove,
                              onPressed: () =>
                                  context.read<CartCubit>().remove(product.id),
                              icon: const Icon(
                                Icons.delete_outline,
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              _summary(context, l10n, cart),
            ],
          );
        },
      ),
    );
  }

  Widget _summary(
    BuildContext context,
    AppLocalizations l10n,
    CartState cart,
  ) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.card,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: BlocBuilder<CouponCubit, CouponState>(
        builder: (BuildContext context, CouponState coupon) {
          final double discount = coupon.discountFor(cart.subtotal);
          final double total = cart.subtotal - discount + cart.shipping;

          return Column(
            children: <Widget>[
              CouponField(subtotal: cart.subtotal),
              const SizedBox(height: AppSpacing.md),
              _row(
                l10n.subtotal,
                formatPrice(cart.subtotal, currency: l10n.currency),
              ),
              if (discount > 0) ...<Widget>[
                const SizedBox(height: AppSpacing.xs),
                _row(
                  l10n.discount,
                  '-${formatPrice(discount, currency: l10n.currency)}',
                ),
              ],
              const SizedBox(height: AppSpacing.xs),
              _row(
                l10n.shipping,
                cart.shipping == 0
                    ? l10n.free
                    : formatPrice(cart.shipping, currency: l10n.currency),
              ),
              const Divider(height: AppSpacing.lg),
              _row(
                l10n.total,
                formatPrice(total, currency: l10n.currency),
                bold: true,
              ),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(
                label: l10n.placeOrder,
                icon: Icons.arrow_forward,
                accent: true,
                onPressed: () => context.push(AppRoutes.checkout),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    final FontWeight weight = bold ? FontWeight.w700 : FontWeight.w500;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(label, style: TextStyle(fontWeight: weight)),
        Text(
          value,
          style: TextStyle(
            fontWeight: weight,
            color: bold ? AppColors.accent : AppColors.ink,
          ),
        ),
      ],
    );
  }
}
