import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum BannerTone { error, warn, ok, mute, info }

/// One-line message banner with an icon tile and optional supporting line.
///
/// Tones follow the design: error (red tint), warn (amber tint), ok (green
/// tint), mute (soft grey) and info (accent tint).
class Banner extends StatelessWidget {
  const Banner({
    required this.message,
    this.tone = BannerTone.error,
    this.icon,
    this.supporting,
    this.onTap,
    this.actionLabel,
    super.key,
  });

  final String message;
  final BannerTone tone;
  final IconData? icon;
  final String? supporting;
  final VoidCallback? onTap;
  final String? actionLabel;

  Color get _fill {
    switch (tone) {
      case BannerTone.error:
        return AppColors.errorTint;
      case BannerTone.warn:
        return const Color(0xFF3A2C12);
      case BannerTone.ok:
        return AppColors.successTint;
      case BannerTone.mute:
        return AppColors.soft;
      case BannerTone.info:
        return AppColors.accentTint;
    }
  }

  Color get _border {
    switch (tone) {
      case BannerTone.error:
        return const Color(0xFF5A2A24);
      case BannerTone.warn:
        return const Color(0xFF6B5518);
      case BannerTone.ok:
        return AppColors.successBorder;
      case BannerTone.mute:
        return AppColors.border;
      case BannerTone.info:
        return AppColors.accentTintBorder;
    }
  }

  Color get _ink {
    switch (tone) {
      case BannerTone.error:
        return const Color(0xFFF0A49B);
      case BannerTone.warn:
        return const Color(0xFFF2C879);
      case BannerTone.ok:
        return AppColors.successDark;
      case BannerTone.mute:
        return AppColors.inkSoft;
      case BannerTone.info:
        return AppColors.accentInk;
    }
  }

  Color get _iconFill {
    switch (tone) {
      case BannerTone.error:
        return AppColors.error;
      case BannerTone.warn:
        return AppColors.warning;
      case BannerTone.ok:
        return AppColors.success;
      case BannerTone.mute:
        return AppColors.muted;
      case BannerTone.info:
        return AppColors.accent;
    }
  }

  IconData get _icon {
    if (icon != null) {
      return icon!;
    }
    switch (tone) {
      case BannerTone.error:
        return Icons.error_outline;
      case BannerTone.warn:
        return Icons.warning_amber_rounded;
      case BannerTone.ok:
        return Icons.check_circle_outline;
      case BannerTone.mute:
        return Icons.info_outline;
      case BannerTone.info:
        return Icons.sms_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget content = Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: _fill,
        borderRadius: BorderRadius.circular(AppSpacing.radius),
        border: Border.all(color: _border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: _iconFill,
              shape: BoxShape.circle,
            ),
            child: Icon(_icon, size: 15, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  message,
                  style: TextStyle(
                    color: _ink,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    height: 1.55,
                  ),
                ),
                if (supporting != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    supporting!,
                    style: TextStyle(
                      color: _ink.withValues(alpha: 0.72),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      height: 1.5,
                    ),
                  ),
                ],
                if (actionLabel != null) ...<Widget>[
                  const SizedBox(height: 4),
                  InkWell(
                    onTap: onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(
                        actionLabel!,
                        style: TextStyle(
                          color: _ink,
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null || actionLabel != null) {
      return content;
    }
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radius),
      child: content,
    );
  }
}
