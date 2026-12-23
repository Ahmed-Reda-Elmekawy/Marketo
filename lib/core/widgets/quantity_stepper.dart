import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Minus / value / plus control used in the cart and on the product page.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
    this.compact = false,
    super.key,
  });

  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final double side = compact ? 32 : 40;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.soft,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _stepButton(Icons.remove, onDecrement, side),
          SizedBox(
            width: side,
            child: Text(
              '$value',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          _stepButton(Icons.add, onIncrement, side),
        ],
      ),
    );
  }

  Widget _stepButton(IconData icon, VoidCallback onTap, double side) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: SizedBox(
        width: side,
        height: side,
        child: Icon(icon, size: 18, color: AppColors.ink),
      ),
    );
  }
}
