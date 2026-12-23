import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../../l10n/app_localizations.dart';
import '../utils/formatters.dart';

/// Price with an optional crossed-out previous price.
class PriceTag extends StatelessWidget {
  const PriceTag({
    required this.price,
    this.oldPrice,
    this.size = 15,
    super.key,
  });

  final double price;
  final double? oldPrice;
  final double size;

  @override
  Widget build(BuildContext context) {
    final String currency = AppLocalizations.of(context).currency;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      children: <Widget>[
        Text(
          formatPrice(price, currency: currency),
          style: TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
        if (oldPrice != null && oldPrice! > price)
          Text(
            formatPrice(oldPrice!, currency: currency),
            style: TextStyle(
              fontSize: size - 3,
              color: AppColors.muted,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}
