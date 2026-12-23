import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' hide Banner;

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/banner.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/order_record.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';
import 'my_orders_page.dart';

/// Order tracking (screen 28): read-only status timeline, ETA, items,
/// address, money snapshot and the support row.
class OrderTrackingPage extends StatelessWidget {
  const OrderTrackingPage({required this.orderId, super.key});

  final String orderId;

  static const List<String> _steps = <String>[
    'confirmed',
    'preparing',
    'on_the_way',
    'delivered',
  ];

  int _currentIndex(String status) {
    final int index = _steps.indexOf(status);
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<AccountCubit, AccountState>(
          builder: (BuildContext context, AccountState state) {
            final OrderRecord? order =
                context.read<AccountCubit>().orderById(orderId);
            return Column(
              children: <Widget>[
                MarketoAppBar(
                  showBack: true,
                  onBack: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go(AppRoutes.myOrders);
                    }
                  },
                  title: l10n.t('order-tracking.title'),
                  trailing: order == null
                      ? null
                      : Text(
                          '#${order.orderNumber}',
                          textDirection: TextDirection.ltr,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                ),
                Expanded(
                  child: order == null
                      ? EmptyState(
                          icon: Icons.receipt_long_outlined,
                          title: l10n.t('order-tracking.notFound'),
                          message: l10n.t('order-tracking.timelineNote'),
                          actionLabel: l10n.t('common.back'),
                          onAction: () => context.go(AppRoutes.catalog),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                          children: <Widget>[
                            if (order.status == 'cancelled')
                              Banner(
                                message: l10n.t('order-tracking.cancelled'),
                                tone: BannerTone.error,
                                supporting:
                                    l10n.t('order-tracking.cancelledBody'),
                              )
                            else
                              _TimelineCard(
                                order: order,
                                steps: _steps,
                                currentIndex: _currentIndex(order.status),
                                l10n: l10n,
                              ),
                            const SizedBox(height: 12),
                            _EtaCard(order: order, l10n: l10n),
                            const SizedBox(height: 12),
                            _ItemsCard(order: order, language: language, l10n: l10n),
                            const SizedBox(height: 12),
                            _AddressCard(order: order, l10n: l10n),
                            const SizedBox(height: 12),
                            _MoneyCard(order: order, l10n: l10n),
                            const SizedBox(height: 12),
                            AppCard(
                              radius: 16,
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: <Widget>[
                                  Expanded(
                                    child: Text(
                                      l10n.t('order-tracking.help'),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => context.push(AppRoutes.help),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 4,
                                      ),
                                      child: Text(
                                        l10n.t('order-tracking.helpAction'),
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.accent,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.order,
    required this.steps,
    required this.currentIndex,
    required this.l10n,
  });

  final OrderRecord order;
  final List<String> steps;
  final int currentIndex;
  final AppLocalizations l10n;

  String _stepLabel(String step) {
    switch (step) {
      case 'preparing':
        return l10n.t('order-tracking.preparing');
      case 'on_the_way':
        return l10n.t('order-tracking.onTheWay');
      case 'delivered':
        return l10n.t('order-tracking.delivered');
      case 'confirmed':
      default:
        return l10n.t('order-tracking.confirmed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < steps.length; i++)
            _TimelineStep(
              label: _stepLabel(steps[i]),
              done: i <= currentIndex,
              current: i == currentIndex,
              timestamp: i == 0 && i <= currentIndex
                  ? l10n.date(order.createdAt)
                  : null,
              showConnector: i < steps.length - 1,
            ),
          const SizedBox(height: 6),
          Text(
            l10n.t('order-tracking.timelineNote'),
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: AppColors.subtle,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.label,
    required this.done,
    required this.current,
    required this.showConnector,
    this.timestamp,
  });

  final String label;
  final bool done;
  final bool current;
  final String? timestamp;
  final bool showConnector;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 20,
            child: Column(
              children: <Widget>[
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: done ? AppColors.accent : AppColors.card,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: done ? AppColors.accent : AppColors.border,
                      width: 1.5,
                    ),
                  ),
                  child: done
                      ? const Icon(
                          Icons.check_rounded,
                          size: 13,
                          color: Colors.white,
                        )
                      : null,
                ),
                if (showConnector)
                  Expanded(
                    child: Container(
                      width: 1.5,
                      margin: const EdgeInsets.symmetric(vertical: 3),
                      color: done && !current
                          ? AppColors.accent
                          : AppColors.border,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showConnector ? 14 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: done ? AppColors.ink : AppColors.muted,
                    ),
                  ),
                  if (timestamp != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      timestamp!,
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EtaCard extends StatelessWidget {
  const _EtaCard({required this.order, required this.l10n});

  final OrderRecord order;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool delivered = order.status == 'delivered';
    final DateTime eta = order.createdAt.add(const Duration(days: 4));
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.local_shipping_outlined,
              size: 19,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.t(
                    delivered ? 'order-tracking.deliveredOn' : 'order-tracking.eta',
                  ),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.date(delivered ? order.createdAt : eta),
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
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
    );
  }
}

class _ItemsCard extends StatelessWidget {
  const _ItemsCard({
    required this.order,
    required this.language,
    required this.l10n,
  });

  final OrderRecord order;
  final String language;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.t('order-tracking.items'),
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
            ),
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < order.lines.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 10),
            _ItemRow(line: order.lines[i], language: language),
          ],
        ],
      ),
    );
  }
}

class _ItemRow extends StatelessWidget {
  const _ItemRow({required this.line, required this.language});

  final OrderLine line;
  final String language;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        OrderThumb(source: line.imageUrl, size: 64),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                line.name(language),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: <Widget>[
                  Text(
                    '× ${line.quantity}',
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.muted,
                    ),
                  ),
                  const Spacer(),
                  MoneyText(
                    value: line.lineTotal,
                    size: 13,
                    weight: FontWeight.w800,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({required this.order, required this.l10n});

  final OrderRecord order;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AppColors.accentTint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              size: 18,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  l10n.t('order-tracking.address'),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  order.addressText,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.phone,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.order, required this.l10n});

  final OrderRecord order;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final bool free = order.shipping == 0;
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(14),
      child: Column(
        children: <Widget>[
          _MoneyRow(
            label: l10n.t('checkout.subtotal'),
            value: l10n.money(order.subtotal),
          ),
          const SizedBox(height: 10),
          _MoneyRow(
            label: l10n.t('order-tracking.payment'),
            value: l10n.t('order-tracking.cod'),
          ),
          const SizedBox(height: 10),
          _MoneyRow(
            label: l10n.t('checkout.coupon'),
            value: l10n.t('checkout.none'),
          ),
          const SizedBox(height: 10),
          _MoneyRow(
            label: l10n.t('checkout.shipping'),
            value: free
                ? l10n.t('checkout.09')
                : l10n.money(order.shipping),
            valueColor: free ? AppColors.success : AppColors.ink,
          ),
          const SizedBox(height: 12),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 12),
          _MoneyRow(
            label: l10n.t('checkout.total'),
            value: l10n.money(order.total),
            bold: true,
          ),
        ],
      ),
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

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
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontSize: bold ? 15.5 : 12.5,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ?? AppColors.ink,
          ),
        ),
      ],
    );
  }
}
