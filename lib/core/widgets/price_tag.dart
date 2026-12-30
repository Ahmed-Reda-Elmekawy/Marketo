import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../utils/formatters.dart';

/// Money rendered as a bold amount plus the smaller currency word.
class MoneyText extends StatelessWidget {
  const MoneyText({
    required this.value,
    this.size = 14,
    this.weight = FontWeight.w700,
    this.color,
    this.currencyScale = 0.78,
    this.strike = false,
    super.key,
  });

  final num value;
  final double size;
  final FontWeight weight;
  final Color? color;
  final double currencyScale;
  final bool strike;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: l10n.amount(value),
            style: TextStyle(
              fontSize: size,
              fontWeight: weight,
              color: color ?? AppColors.ink,
              decoration: strike ? TextDecoration.lineThrough : null,
              decorationColor: color ?? AppColors.ink,
            ),
          ),
          TextSpan(
            text: ' ${l10n.currencyWord}',
            style: TextStyle(
              fontSize: (size * currencyScale).clamp(9.0, size),
              fontWeight: weight,
              color: color ?? AppColors.ink,
              decoration: strike ? TextDecoration.lineThrough : null,
              decorationColor: color ?? AppColors.ink,
            ),
          ),
        ],
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.clip,
    );
  }
}

/// The fixed 10% badge. Always drawn `10%` in LTR order in both languages.
class DiscountBadge extends StatelessWidget {
  const DiscountBadge({this.compact = false, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 8,
          vertical: compact ? 2 : 4,
        ),
        decoration: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(296),
        ),
        child: Text(
          '10%',
          textDirection: TextDirection.ltr,
          style: TextStyle(
            color: AppColors.tokens.onAmber,
            fontWeight: FontWeight.w800,
            fontSize: compact ? 10 : 11,
            height: 1.1,
          ),
        ),
      ),
    );
  }
}

/// Final price with the struck list price beside it and an optional 10%
/// badge (always LTR).
class PriceTag extends StatelessWidget {
  const PriceTag({
    required this.price,
    this.oldPrice,
    this.size = 15,
    this.showBadge = false,
    this.color,
    super.key,
  });

  final double price;
  final double? oldPrice;
  final double size;
  final bool showBadge;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final bool hasOld = oldPrice != null && oldPrice! > price;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 4,
      children: <Widget>[
        MoneyText(
          value: price,
          size: size,
          weight: FontWeight.w800,
          color: color ?? AppColors.ink,
        ),
        if (hasOld)
          Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              AppLocalizations.of(context).amount(oldPrice!),
              textDirection: TextDirection.ltr,
              style: TextStyle(
                fontSize: (size * 0.74).clamp(10.0, size),
                fontWeight: FontWeight.w600,
                color: AppColors.muted,
                decoration: TextDecoration.lineThrough,
                decorationColor: AppColors.muted,
              ),
            ),
          ),
        if (showBadge) const DiscountBadge(),
      ],
    );
  }
}

/// Legacy helper kept for callers that need a plain formatted string.
String priceLabel(BuildContext context, num value) => formatPrice(
  value.toDouble(),
  currency: AppLocalizations.of(context).currencyWord,
);
