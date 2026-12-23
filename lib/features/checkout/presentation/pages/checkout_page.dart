import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/error/failures.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_fields.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/address.dart';
import '../../../account/domain/entities/order_record.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import '../../../account/presentation/cubit/account_state.dart';
import '../../../cart/domain/entities/cart_item.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../domain/order_repository.dart';

/// Checkout (frame 22): address, contact details, standard delivery, cash on
/// delivery only, summary and the confirm bar that creates the order.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  bool _placed = false;
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final AccountState account = context.read<AccountCubit>().state;
    _name.text = account.profile?.name ?? '';
    final Address? address = account.selectedAddress;
    _phone.text = (address != null && address.phone.isNotEmpty)
        ? address.phone
        : (account.profile?.phone ?? '');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_placed) {
      _placed = true;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _placeOrder(AppLocalizations l10n) async {
    if (_submitting) {
      return;
    }
    final CartState cart = context.read<CartCubit>().state;
    final AccountState account = context.read<AccountCubit>().state;
    final Address? address = account.selectedAddress;
    final String name = _name.text.trim();
    final String phone = AccountCubit.normalizePhone(_phone.text);
    if (cart.isEmpty) {
      setState(() => _error = l10n.t('checkout.emptyCart'));
      return;
    }
    if (address == null) {
      setState(() => _error = l10n.t('checkout.noAddress'));
      return;
    }
    if (name.isEmpty) {
      setState(() => _error = l10n.t('validation.name'));
      return;
    }
    if (!RegExp(r'^01[0-9]{9}$').hasMatch(phone)) {
      setState(() => _error = l10n.t('validation.phone'));
      return;
    }

    final String language = l10n.languageCode;
    final String addressText =
        '${address.lineOne(language)}، ${address.lineTwo(language)}';
    final String city = address.city(language);
    setState(() {
      _submitting = true;
      _error = null;
    });
    try {
      final String orderNumber =
          await context.read<OrderRepository>().submitOrder(
                customerName: name,
                phone: phone,
                address: addressText,
                city: city,
                items: cart.items,
                paymentMethod: 'cod',
              );
      if (!mounted) {
        return;
      }
      final OrderRecord order = OrderRecord(
        id: orderNumber,
        orderNumber: orderNumber,
        createdAt: DateTime.now(),
        lines: cart.items
            .map(
              (CartItem item) => OrderLine(
                productId: item.product.id,
                nameAr: item.product.nameAr,
                nameEn: item.product.nameEn,
                imageUrl: item.product.imageUrl.isNotEmpty
                    ? item.product.imageUrl
                    : item.product.imageAsset,
                quantity: item.quantity,
                unitPrice: item.product.price,
              ),
            )
            .toList(growable: false),
        subtotal: cart.subtotal,
        shipping: cart.shipping,
        total: cart.total,
        addressText: addressText,
        addressCity: city,
        customerName: name,
        phone: phone,
      );
      await context.read<AccountCubit>().saveOrder(order);
      if (!mounted) {
        return;
      }
      context.read<CartCubit>().clear();
      context.pushReplacement(AppRoutes.success, extra: order);
    } on Failure {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = l10n.t('checkout.failed');
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _submitting = false;
          _error = l10n.t('checkout.failed');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
              child: Row(
                children: <Widget>[
                  CircleIconButton(
                    size: 36,
                    iconSize: 18,
                    icon: Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_right
                        : Icons.chevron_left,
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go(AppRoutes.cart);
                      }
                    },
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      l10n.t('checkout.title'),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ),
                  const _StepIndicator(),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<CartCubit, CartState>(
                builder: (BuildContext context, CartState cart) {
                  return BlocBuilder<AccountCubit, AccountState>(
                    builder: (BuildContext context, AccountState account) {
                      final Address? address = account.selectedAddress;
                      final bool free = cart.shipping == 0;
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        children: <Widget>[
                          Text(
                            l10n.t('checkout.address'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          if (address == null)
                            AppCard(
                              onTap: () => context.push(AppRoutes.newAddress),
                              child: Row(
                                children: <Widget>[
                                  const _Tile(
                                    icon: Icons.location_on_outlined,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      l10n.t('checkout.addAddress'),
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.accent,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.add_circle_outline_rounded,
                                    size: 18,
                                    color: AppColors.accent,
                                  ),
                                ],
                              ),
                            )
                          else
                            AppCard(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  const _Tile(
                                    icon: Icons.location_on_outlined,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          l10n.t(address.labelKey),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${address.lineOne(language)}، ${address.lineTwo(language)}',
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.muted,
                                            height: 1.6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () =>
                                        context.push(AppRoutes.addressesSelect),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        l10n.t('checkout.05'),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.t('checkout.contact'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppTextField(
                            controller: _name,
                            label: l10n.t('checkout.name'),
                            textInputAction: TextInputAction.next,
                            onChanged: (_) => setState(() => _error = null),
                          ),
                          const SizedBox(height: 10),
                          AppTextField(
                            controller: _phone,
                            label: l10n.t('checkout.phone'),
                            ltr: true,
                            prefixText: '+20 ',
                            keyboardType: TextInputType.phone,
                            formatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(10),
                            ],
                            onChanged: (_) => setState(() => _error = null),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.t('checkout.deliveryMethod'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          AppCard(
                            child: Row(
                              children: <Widget>[
                                const _Tile(
                                  icon: Icons.local_shipping_outlined,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.t('checkout.standard'),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        l10n.t('checkout.standardLine'),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.muted,
                                          height: 1.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                free
                                    ? Text(
                                        l10n.t('checkout.09'),
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.success,
                                        ),
                                      )
                                    : MoneyText(
                                        value: cart.shipping,
                                        size: 12,
                                        weight: FontWeight.w800,
                                      ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.t('checkout.payment'),
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.card,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.accent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: const BoxDecoration(
                                    color: AppColors.accent,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    size: 13,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Icon(
                                  Icons.payments_outlined,
                                  size: 18,
                                  color: AppColors.ink,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.t('checkout.cod'),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                      Text(
                                        l10n.t('checkout.payCourier'),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: <Widget>[
                                _RowLine(
                                  label: l10n.t('checkout.subtotal'),
                                  child: MoneyText(
                                    value: cart.subtotal,
                                    size: 12.5,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _RowLine(
                                  label: l10n.t('checkout.coupon'),
                                  child: Text(
                                    l10n.t('checkout.none'),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _RowLine(
                                  label: l10n.t('checkout.shipping'),
                                  child: free
                                      ? Text(
                                          l10n.t('checkout.09'),
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.success,
                                          ),
                                        )
                                      : MoneyText(
                                          value: cart.shipping,
                                          size: 12.5,
                                        ),
                                ),
                                const SizedBox(height: 12),
                                const Divider(
                                  height: 1,
                                  color: AppColors.border,
                                ),
                                const SizedBox(height: 12),
                                _RowLine(
                                  label: l10n.t('checkout.total'),
                                  labelStyle: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                  child: MoneyText(
                                    value: cart.total,
                                    size: 15.5,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (BuildContext context, CartState cart) {
          final bool hasAddress = context
                  .watch<AccountCubit>()
                  .state
                  .selectedAddress !=
              null;
          return Container(
            decoration: const BoxDecoration(
              color: AppColors.background,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (_error != null) ...<Widget>[
                      Banner(message: _error!, tone: BannerTone.error),
                      const SizedBox(height: 10),
                    ],
                    PrimaryButton(
                      label: l10n.t(
                        'checkout.confirm',
                        args: <String, String>{
                          'total': l10n.money(cart.total),
                        },
                      ),
                      loading: _submitting,
                      onPressed:
                          cart.isEmpty || !hasAddress ? null : () => _placeOrder(l10n),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 18,
          height: 18,
          decoration: const BoxDecoration(
            color: AppColors.successTint,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.check_rounded,
            size: 12,
            color: AppColors.success,
          ),
        ),
        Container(width: 24, height: 2, color: AppColors.accent),
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
          child: const Text(
            '2',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
        ),
        Container(width: 24, height: 2, color: AppColors.border),
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.soft,
            shape: BoxShape.circle,
          ),
          child: const Text(
            '3',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.muted,
            ),
          ),
        ),
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: AppColors.accentTint,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 18, color: AppColors.accent),
    );
  }
}

class _RowLine extends StatelessWidget {
  const _RowLine({
    required this.label,
    required this.child,
    this.labelStyle,
  });

  final String label;
  final Widget child;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: labelStyle ??
                const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.muted,
                ),
          ),
        ),
        child,
      ],
    );
  }
}
