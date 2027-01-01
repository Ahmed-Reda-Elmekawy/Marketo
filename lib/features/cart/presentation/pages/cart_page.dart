import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/bidi_text.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../core/widgets/quantity_stepper.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../catalog/domain/entities/product.dart';
import '../../../catalog/presentation/widgets/product_image.dart';
import '../../domain/entities/cart_item.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';

/// Cart (frame 21): line items, free-shipping strip, coupon row, summary and
/// the sticky checkout bar. Empty state follows frame 30.
class CartPage extends StatelessWidget {
  const CartPage({super.key});

  Future<void> _confirmClear(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    final bool? clear = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.t('cart.clearTitle')),
        content: Text(l10n.t('cart.clearBody')),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.t('common.cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              l10n.t('cart.clearConfirm'),
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
    if (clear == true && context.mounted) {
      context.read<CartCubit>().clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;

    return SafeArea(
      bottom: false,
      child: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState cart) {
          if (cart.isEmpty) {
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
                  child: Text(
                    l10n.t('cart.title'),
                    style: TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Expanded(
                  child: EmptyState(
                    icon: Icons.shopping_cart_outlined,
                    tinted: false,
                    title: l10n.t('cart.empty'),
                    message: l10n.t('cart.emptyBody'),
                    actionLabel: l10n.t('cart.shopNow'),
                    onAction: () => context.go(AppRoutes.catalog),
                    footnote: l10n.t('cart.shippingFreeAbove'),
                  ),
                ),
              ],
            );
          }

          return Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  8,
                  AppSpacing.xl,
                  8,
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            l10n.t('cart.title'),
                            style: TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            cart.itemCount == 1
                                ? l10n.t('cart.itemCountOne')
                                : l10n.t('cart.itemCount', args: <String, String>{
                                    'n': l10n.amount(cart.itemCount),
                                  }),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    CircleIconButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: l10n.t('cart.clearTitle'),
                      onPressed: () => _confirmClear(context, l10n),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    4,
                    AppSpacing.xl,
                    AppSpacing.xl,
                  ),
                  children: <Widget>[
                    for (final CartItem item in cart.items) ...<Widget>[
                      _CartLine(item: item, language: language),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
                    _FreeShippingStrip(cart: cart, l10n: l10n),
                    const SizedBox(height: 12),
                    _CouponRow(l10n: l10n),
                    const SizedBox(height: 12),
                    _SummaryCard(cart: cart, l10n: l10n),
                  ],
                ),
              ),
              _StickyCheckout(cart: cart, l10n: l10n),
            ],
          );
        },
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  const _CartLine({required this.item, required this.language});

  final CartItem item;
  final String language;

  @override
  Widget build(BuildContext context) {
    final Product product = item.product;
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Container(
              width: 64,
              height: 64,
              color: AppColors.plate,
              padding: const EdgeInsets.all(6),
              child: ProductImage(product: product, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                BidiText(
                  product.name(language),
                  expand: true,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                    height: 1.4,
                  ),
                ),
                if (item.variantLabel.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  BidiText(
                    item.variantLabel,
                    expand: true,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                if (product.sku.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 4),
                  Text(
                    product.sku,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: MoneyText(
                        value: product.price,
                        size: 13,
                        weight: FontWeight.w800,
                      ),
                    ),
                    QuantityStepper(
                      compact: true,
                      value: item.quantity,
                      onIncrement: () =>
                          context.read<CartCubit>().increment(product.id),
                      onDecrement: () =>
                          context.read<CartCubit>().decrement(product.id),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FreeShippingStrip extends StatelessWidget {
  const _FreeShippingStrip({required this.cart, required this.l10n});

  final CartState cart;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool free = cart.qualifiesForFreeShipping;
    final double progress = (cart.subtotal / CartState.freeShippingThreshold)
        .clamp(0.0, 1.0)
        .toDouble();
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.successTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.successBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(
                Icons.check_circle_rounded,
                size: 16,
                color: AppColors.success,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  free
                      ? l10n.t('cart.freeShipping')
                      : l10n.t(
                          'cart.freeShippingRemaining',
                          args: <String, String>{
                            'amount': l10n.money(cart.remainingForFreeShipping),
                          },
                        ),
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.successDark,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 4,
              backgroundColor: AppColors.successBorder,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponRow extends StatelessWidget {
  const _CouponRow({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48,
      padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              l10n.t('cart.coupon'),
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () {
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(content: Text(l10n.t('cart.couponUnavailable'))),
                );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Text(
                l10n.t('cart.apply'),
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.cart, required this.l10n});

  final CartState cart;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool free = cart.shipping == 0;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: <Widget>[
          _SummaryRow(
            label: l10n.t('cart.11'),
            value: MoneyText(
              value: cart.subtotal,
              size: 12.5,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          _SummaryRow(
            label: l10n.t('cart.13'),
            value: free
                ? Text(
                    l10n.t('cart.14'),
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  )
                : MoneyText(
                    value: cart.shipping,
                    size: 12.5,
                    weight: FontWeight.w700,
                  ),
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          _SummaryRow(
            label: l10n.t('cart.15'),
            labelStyle: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
            ),
            value: MoneyText(
              value: cart.total,
              size: 16,
              weight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.labelStyle,
  });

  final String label;
  final Widget value;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: labelStyle ??
                TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
          ),
        ),
        value,
      ],
    );
  }
}

class _StickyCheckout extends StatelessWidget {
  const _StickyCheckout({required this.cart, required this.l10n});

  final CartState cart;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool free = cart.shipping == 0;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                free ? l10n.t('cart.eta') : l10n.t('cart.etaPaid'),
                maxLines: 2,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.inkSoft,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 8),
              PrimaryButton(
                label: l10n.t(
                  'cart.checkout',
                  args: <String, String>{'total': l10n.money(cart.total)},
                ),
                onPressed: () => context.push(AppRoutes.checkout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
