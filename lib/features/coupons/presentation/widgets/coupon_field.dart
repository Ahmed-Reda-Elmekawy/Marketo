import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/coupon_repository.dart';
import '../cubit/coupon_cubit.dart';
import '../cubit/coupon_state.dart';

/// Coupon entry with its five states: empty, checking, applied, invalid and
/// expired (plus the minimum-subtotal case).
class CouponField extends StatefulWidget {
  const CouponField({required this.subtotal, super.key});

  final double subtotal;

  @override
  State<CouponField> createState() => _CouponFieldState();
}

class _CouponFieldState extends State<CouponField> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocBuilder<CouponCubit, CouponState>(
      builder: (BuildContext context, CouponState state) {
        if (state.isApplied) {
          return _applied(context, l10n, state);
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: TextField(
                    controller: _controller,
                    enabled: !state.checking,
                    textCapitalization: TextCapitalization.characters,
                    onSubmitted: (String value) => context
                        .read<CouponCubit>()
                        .apply(value, widget.subtotal),
                    decoration: InputDecoration(
                      labelText: l10n.couponTitle,
                      hintText: l10n.couponHint,
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: state.checking
                        ? null
                        : () => context
                            .read<CouponCubit>()
                            .apply(_controller.text, widget.subtotal),
                    child: Text(
                      state.checking ? l10n.couponChecking : l10n.couponApply,
                    ),
                  ),
                ),
              ],
            ),
            if (_message(l10n, state) != null) ...<Widget>[
              const SizedBox(height: AppSpacing.xs),
              Text(
                _message(l10n, state)!,
                style: const TextStyle(
                  color: Color(0xFFDC2626),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  String? _message(AppLocalizations l10n, CouponState state) {
    switch (state.status) {
      case CouponStatus.empty:
      case CouponStatus.applied:
        return null;
      case CouponStatus.invalid:
        return l10n.couponInvalid;
      case CouponStatus.expired:
        return l10n.couponExpired;
      case CouponStatus.belowMinimum:
        return l10n.couponBelowMinimum;
      case CouponStatus.alreadyUsed:
        return l10n.couponAlreadyUsed;
    }
  }

  Widget _applied(
    BuildContext context,
    AppLocalizations l10n,
    CouponState state,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.local_offer_outlined, size: 18),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  state.code,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  '${l10n.couponApplied} · '
                  '-${formatPrice(state.discountFor(widget.subtotal), currency: l10n.currency)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.couponRemove,
            onPressed: () {
              _controller.clear();
              context.read<CouponCubit>().clear();
            },
            icon: const Icon(Icons.close, size: 18),
          ),
        ],
      ),
    );
  }
}
