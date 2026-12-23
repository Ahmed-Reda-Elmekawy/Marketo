import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// The single primary action button: ink background, accent icon, 52 high.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    this.onPressed,
    this.icon,
    this.accent = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final Widget content = icon == null
        ? Text(label)
        : Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18),
              const SizedBox(width: 8),
              Text(label),
            ],
          );

    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: accent
            ? FilledButton.styleFrom(backgroundColor: AppColors.accent)
            : null,
        child: content,
      ),
    );
  }
}
