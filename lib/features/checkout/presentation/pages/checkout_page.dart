import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../cart/presentation/cubit/cart_cubit.dart';
import '../../../cart/presentation/cubit/cart_state.dart';
import '../../../catalog/domain/entities/product.dart';

/// Checkout form: contact details, delivery address, order summary and the
/// confirmation action. Nothing is sent to a backend in this stage.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = Localizations.localeOf(context).languageCode;
    final CartState cart = context.watch<CartCubit>().state;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkout)),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: <Widget>[
            _sectionTitle(l10n.contactDetails),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.fullName),
              validator: (String? value) => (value == null ||
                      value.trim().isEmpty)
                  ? l10n.fieldRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              inputFormatters: <TextInputFormatter>[
                FilteringTextInputFormatter.digitsOnly,
              ],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(labelText: l10n.phone),
              validator: (String? value) {
                final String phone = (value ?? '').trim();
                if (phone.isEmpty) {
                  return l10n.fieldRequired;
                }
                if (phone.length < 10) {
                  return l10n.invalidPhone;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionTitle(l10n.deliveryDetails),
            TextFormField(
              controller: _cityController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(labelText: 'المدينة / City'),
              validator: (String? value) => (value == null ||
                      value.trim().isEmpty)
                  ? l10n.fieldRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _addressController,
              maxLines: 3,
              decoration: InputDecoration(labelText: l10n.address),
              validator: (String? value) => (value == null ||
                      value.trim().isEmpty)
                  ? l10n.fieldRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            _sectionTitle(l10n.orderSummary),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  children: <Widget>[
                    for (final item in cart.items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                '${item.quantity} x '
                                '${item.product.name(language)}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Text(
                              formatPrice(item.lineTotal),
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    const Divider(),
                    _totalRow(l10n.subtotal, formatPrice(cart.subtotal)),
                    const SizedBox(height: AppSpacing.xs),
                    _totalRow(
                      l10n.shipping,
                      cart.shipping == 0
                          ? l10n.free
                          : formatPrice(cart.shipping),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _totalRow(l10n.total, formatPrice(cart.total), bold: true),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.freeShippingNote,
              style: const TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: l10n.placeOrder,
              icon: Icons.check_circle_outline,
              accent: true,
              onPressed: () => _submit(context, cart),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Text(
        text,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
      ),
    );
  }

  Widget _totalRow(String label, String value, {bool bold = false}) {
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

  void _submit(BuildContext context, CartState cart) {
    final FormState? form = _formKey.currentState;
    if (form == null || !form.validate()) {
      return;
    }
    if (cart.isEmpty) {
      context.go(AppRoutes.catalog);
      return;
    }
    final String orderNumber = generateOrderNumber();
    context.read<CartCubit>().clear();
    context.go(AppRoutes.success, extra: orderNumber);
  }
}

/// Small helper so the summary can reuse the product type without importing
/// it in several places.
typedef CheckoutLine = Product;
