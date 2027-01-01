import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Minus / value / plus control used in the cart and on the product page.
///
/// The compact control is 32 pt high and 72 pt wide (24 pt sides and
/// value), matching the product-card design; a null callback disables
/// that side. The minus / value / plus order stays left-to-right in
/// both languages, and the step icons use the amber price token.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
    super.key,
  });

  final int value;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double height = compact ? 32 : 38;
    final double side = compact ? 24 : 34;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _stepButton(Icons.remove, onDecrement, side, height),
            SizedBox(
              width: compact ? 24 : 26,
              child: Text(
                '$value',
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5,
                  color: AppColors.ink,
                ),
              ),
            ),
            _stepButton(Icons.add, onIncrement, side, height),
          ],
        ),
      ),
    );
  }

  Widget _stepButton(
    IconData icon,
    VoidCallback? onTap,
    double side,
    double height,
  ) {
    final Color color = onTap == null ? AppColors.subtle : AppColors.accentInk;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: side,
        height: height,
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
