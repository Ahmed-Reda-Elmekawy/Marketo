import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/price_tag.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/entities/order_record.dart';
import '../cubit/account_cubit.dart';
import '../cubit/account_state.dart';

/// Status pill colours shared by My orders and Order tracking.
({Color fill, Color foreground}) orderStatusTone(String status) {
  switch (status) {
    case 'delivered':
      return (
        fill: AppColors.successTint,
        foreground: AppColors.successInk,
      );
    case 'cancelled':
      return (fill: AppColors.soft, foreground: AppColors.muted);
    case 'preparing':
    case 'on_the_way':
    case 'confirmed':
    default:
      return (fill: AppColors.accentTint, foreground: AppColors.accentInk);
  }
}

/// Status label key inside the `orders.status.*` namespace.
String orderStatusShortKey(String status) {
  switch (status) {
    case 'preparing':
      return 'orders.status.preparing';
    case 'on_the_way':
      return 'orders.status.onTheWay';
    case 'delivered':
      return 'orders.status.delivered';
    case 'cancelled':
      return 'orders.status.cancelled';
    case 'confirmed':
    default:
      return 'orders.status.confirmed';
  }
}

/// A 40 pt order line thumbnail that loads network/asset snapshots and falls
/// back to the neutral placeholder.
class OrderThumb extends StatelessWidget {
  const OrderThumb({required this.source, this.size = 40, super.key});

  final String source;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Image.asset(
      'assets/branding/product_placeholder.png',
      key: const Key('product-image-placeholder'),
      fit: BoxFit.contain,
    );
    Widget child;
    if (source.startsWith('http')) {
      child = Image.network(
        source,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (source.isNotEmpty) {
      child = Image.asset(
        source,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => fallback,
      );
    } else {
      child = fallback;
    }
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.plate,
        borderRadius: BorderRadius.circular(8),
      ),
      child: child,
    );
  }
}

/// My orders (screen 27): newest-first list of the local order snapshots with
/// status, date, item thumbnails and total.
class MyOrdersPage extends StatelessWidget {
  const MyOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final String language = l10n.languageCode;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            MarketoAppBar(
              showBack: true,
              onBack: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(AppRoutes.account);
                }
              },
              title: l10n.t('orders.title'),
            ),
            Expanded(
              child: BlocBuilder<AccountCubit, AccountState>(
                builder: (BuildContext context, AccountState state) {
                  final List<OrderRecord> orders = state.orders;
                  if (orders.isEmpty) {
                    return EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: l10n.t('orders.empty'),
                      message: l10n.t('orders.emptyBody'),
                      actionLabel: l10n.t('orders.shopNow'),
                      onAction: () => context.go(AppRoutes.catalog),
                    );
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: orders.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (BuildContext context, int index) {
                      final OrderRecord order = orders[index];
                      return _OrderCard(
                        order: order,
                        language: language,
                        l10n: l10n,
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.language,
    required this.l10n,
  });

  final OrderRecord order;
  final String language;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final tone = orderStatusTone(order.status);
    final List<OrderLine> lines = order.lines;
    final int extras = lines.length - 3;
    return AppCard(
      radius: 16,
      padding: const EdgeInsets.all(12),
      onTap: () => context.push(AppRoutes.orderTrackingPath(order.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.t(
                    'orders.orderNo',
                    args: <String, String>{'number': '#${order.orderNumber}'},
                  ),
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              StatusPill(
                label: l10n.t(orderStatusShortKey(order.status)),
                fill: tone.fill,
                foreground: tone.foreground,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.date(order.createdAt),
            textDirection: TextDirection.ltr,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              color: AppColors.muted,
            ),
          ),
          if (lines.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Row(
              children: <Widget>[
                for (final OrderLine line in lines.take(3)) ...<Widget>[
                  OrderThumb(source: line.imageUrl),
                  const SizedBox(width: 6),
                ],
                if (extras > 0)
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.soft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '+$extras',
                      textDirection: TextDirection.ltr,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  order.itemCount == 1
                      ? l10n.t('orders.itemsCountOne')
                      : l10n.t(
                          'orders.itemsCount',
                          args: <String, String>{
                            'n': l10n.amount(order.itemCount),
                          },
                        ),
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                  ),
                ),
              ),
              MoneyText(value: order.total, size: 13, weight: FontWeight.w800),
              const SizedBox(width: 6),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left_rounded
                    : Icons.chevron_right_rounded,
                size: 18,
                color: AppColors.muted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
