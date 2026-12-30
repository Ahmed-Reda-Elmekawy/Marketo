import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

/// Shared chrome for the approved wordmark-only auth screens
/// (login, sign up, verify email): the 48 x 48 back button with its
/// vector chevron centered inside, the brush MARKETO wordmark, and
/// the 60 dp amber primary / surface secondary buttons. Geometry and
/// colors come from the central tokens, so every auth screen stays
/// in step when the design system changes.

/// 48 x 48 back button at the start edge: surface fill, subtle
/// outline, radius 16, and the directional chevron centered inside
/// the frame (pointing right in RTL, left in LTR).
class AuthBackButton extends StatelessWidget {
  const AuthBackButton({
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      width: SpacingTokens.touchTarget,
      height: SpacingTokens.touchTarget,
      child: Material(
        color: AppColors.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(RadiusTokens.r16),
          side: BorderSide(color: AppColors.subtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Tooltip(
            message: tooltip,
            child: Center(
              // Material chevrons auto-mirror in RTL; pin the icon to
              // LTR so the chosen glyph keeps pointing the approved
              // way (right in RTL, left in LTR), centered in the frame.
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Icon(
                  rtl
                      ? Icons.chevron_right_rounded
                      : Icons.chevron_left_rounded,
                  size: 26,
                  color: AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The brush MARKETO wordmark alone — white at night, navy in
/// daylight — at the approved 168 x 68 size, centered.
class AuthWordmark extends StatelessWidget {
  const AuthWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final Brightness brightness = AppColors.isDark
        ? Brightness.dark
        : Brightness.light;
    return Center(
      child: Semantics(
        label: 'Marketo',
        image: true,
        child: Image.asset(
          BrandAssets.wordmarkFor(brightness),
          width: 168,
          height: 68,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

/// 60 dp amber primary button, radius 16, dark `onAmber` label at
/// 18 bold. Disabled is amber at 45%; while [loading] a spinner
/// sits beside the label and taps are ignored.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.family,
    required this.onPressed,
    this.loading = false,
    super.key,
  });

  final String label;
  final String family;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      child: FilledButton(
        onPressed: loading ? null : onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (states.contains(WidgetState.disabled)) {
              // The loading state keeps the full amber; only a truly
              // disabled button fades to 45%.
              return loading
                  ? AppColors.tokens.actionAmber
                  : AppColors.tokens.actionAmber.withValues(alpha: 0.45);
            }
            return states.contains(WidgetState.pressed)
                ? AppColors.tokens.actionAmberPressed
                : AppColors.tokens.actionAmber;
          }),
          foregroundColor: WidgetStateProperty.all<Color>(
            AppColors.tokens.onAmber,
          ),
          padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
            const EdgeInsets.symmetric(horizontal: SpacingTokens.s24),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RadiusTokens.r16),
            ),
          ),
          textStyle: WidgetStateProperty.all<TextStyle>(
            TextStyle(
              fontFamily: family,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 26 / 18,
            ),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (loading) ...<Widget>[
              SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.4,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.tokens.onAmber,
                  ),
                ),
              ),
              const SizedBox(width: SpacingTokens.s12),
            ],
            Flexible(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
    );
  }
}

/// 60 dp secondary button: surface fill, subtle outline, radius 16,
/// ink label at 18 bold. The disabled state (the resend countdown)
/// fades the whole button, as in the approved Flow B frame.
class AuthSecondaryButton extends StatelessWidget {
  const AuthSecondaryButton({
    required this.label,
    required this.family,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String family;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null;
    return SizedBox(
      height: 60,
      child: OutlinedButton(
        onPressed: onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all<Color>(AppColors.card),
          foregroundColor: WidgetStateProperty.all<Color>(AppColors.ink),
          padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
            const EdgeInsets.symmetric(horizontal: SpacingTokens.s24),
          ),
          side: WidgetStateProperty.all<BorderSide>(
            BorderSide(color: AppColors.subtle, width: 1.5),
          ),
          shape: WidgetStateProperty.all<OutlinedBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(RadiusTokens.r16),
            ),
          ),
          textStyle: WidgetStateProperty.all<TextStyle>(
            TextStyle(
              fontFamily: family,
              fontSize: 18,
              fontWeight: FontWeight.w700,
              height: 26 / 18,
            ),
          ),
        ),
        child: Opacity(
          opacity: enabled ? 1 : 0.6,
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ),
    );
  }
}
