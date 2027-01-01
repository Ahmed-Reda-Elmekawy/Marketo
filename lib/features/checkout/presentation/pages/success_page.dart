import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../account/domain/entities/order_record.dart';
import '../../../account/presentation/cubit/account_cubit.dart';
import '../../../auth/presentation/widgets/auth_chrome.dart';

/// Success (frame 23): the 168 x 68 MARKETO wordmark centered at
/// the top (white at night, navy in daylight, as on the account
/// confirmation screens), then the placed order with its number,
/// ETA and money summary. Cash on delivery is the only payment
/// method.
class SuccessPage extends StatelessWidget {
  const SuccessPage({this.order, this.orderNumber = '', super.key});

  final OrderRecord? order;
  final String orderNumber;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final OrderRecord? record =
        order ??
        (orderNumber.isEmpty
            ? null
            : context.read<AccountCubit>().orderById(orderNumber));

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        if (!didPop) {
          context.go(AppRoutes.catalog);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: record == null
              ? Column(
                  children: <Widget>[
                    const SizedBox(height: 8),
                    const AuthWordmark(),
                    Expanded(
                      child: EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: l10n.t('success.title'),
                        message: l10n.t('success.body'),
                        actionLabel: l10n.t('success.continue'),
                        onAction: () => context.go(AppRoutes.catalog),
                      ),
                    ),
                  ],
                )
              : Column(
                  children: <Widget>[
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                        children: <Widget>[
                          const AuthWordmark(),
                          const SizedBox(height: 16),
                          Center(
                            child: Container(
                              width: 88,
                              height: 88,
                              decoration: BoxDecoration(
                                color: AppColors.successTint,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_rounded,
                                  size: 30,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            l10n.t('success.title'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${l10n.t('success.body')} ${l10n.t('success.thanks')}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.muted,
                              height: 1.7,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.soft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  l10n.t('success.orderNo'),
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.muted,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '#${record.orderNumber}',
                                    textDirection: TextDirection.ltr,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppCard(
                            child: Row(
                              children: <Widget>[
                                Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: AppColors.accentTint,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    Icons.local_shipping_outlined,
                                    size: 19,
                                    color: AppColors.accent,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        l10n.t('success.eta'),
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        l10n.t('success.etaValue'),
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              children: <Widget>[
                                _SummaryRow(
                                  label: l10n.t('success.products'),
                                  value: l10n.itemsCount(record.itemCount),
                                ),
                                const SizedBox(height: 12),
                                _SummaryRow(
                                  label: l10n.t('success.payment'),
                                  value: l10n.t('checkout.cod'),
                                ),
                                const SizedBox(height: 12),
                                _SummaryRow(
                                  label: l10n.t('success.discount'),
                                  value: l10n.t('checkout.none'),
                                ),
                                const SizedBox(height: 12),
                                _SummaryRow(
                                  label: l10n.t('success.shipping'),
                                  value: record.shipping == 0
                                      ? l10n.t('checkout.09')
                                      : l10n.money(record.shipping),
                                ),
                                const SizedBox(height: 12),
                                Divider(height: 1, color: AppColors.border),
                                const SizedBox(height: 12),
                                _SummaryRow(
                                  label: l10n.t('success.totalDue'),
                                  bold: true,
                                  value: l10n.money(record.total),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          PrimaryButton(
                            label: l10n.t('success.track'),
                            icon: Icons.local_shipping_outlined,
                            onPressed: () => context.push(
                              AppRoutes.orderTrackingPath(record.id),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SecondaryButton(
                            label: l10n.t('success.continue'),
                            onPressed: () => context.go(AppRoutes.catalog),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: bold ? 13.5 : 12.5,
              fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
              color: bold ? AppColors.ink : AppColors.muted,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 15 : 12.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}
