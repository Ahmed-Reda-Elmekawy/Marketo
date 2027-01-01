import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/design_tokens.dart';

/// Shared chrome for the approved wordmark-only auth screens
/// (login, sign up, verify email, email OTP, forgot password, reset
/// OTP, new password, verify phone, code sent, confirm password,
/// password changed and the order-success confirmation): the
/// 48 x 48 back button with its vector
/// chevron centered inside, the brush MARKETO wordmark, the amber
/// primary / surface secondary buttons, the centered title/subtitle
/// screen layout and the amber underlined link. Geometry and colors
/// come from the central tokens, so every auth screen stays in step
/// when the design system changes.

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

/// Amber primary button, radius 16, dark `onAmber` label at 18
/// bold; 60 dp tall by default, 56 dp on the email screens.
/// Disabled is amber at 45%, or — with [surfaceDisabled], as the
/// approved email screens board it — a surface fill with a subtle
/// outline and muted label. While [loading] a spinner sits beside
/// the label and taps are ignored; [success] turns the button
/// green with a check beside the done label.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    required this.label,
    required this.family,
    required this.onPressed,
    this.loading = false,
    this.success = false,
    this.height = 60,
    this.surfaceDisabled = false,
    super.key,
  });

  final String label;
  final String family;
  final VoidCallback? onPressed;
  final bool loading;
  final bool success;
  final double height;
  final bool surfaceDisabled;

  bool get _surfaceDisabled =>
      surfaceDisabled && onPressed == null && !loading && !success;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: FilledButton(
        onPressed: loading || success ? null : onPressed,
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((
            Set<WidgetState> states,
          ) {
            if (success) {
              return AppColors.success;
            }
            if (states.contains(WidgetState.disabled)) {
              // The loading state keeps the full amber; only a truly
              // disabled button fades to 45% (or to the surface
              // style the email screens approve).
              if (loading) {
                return AppColors.tokens.actionAmber;
              }
              return surfaceDisabled
                  ? AppColors.card
                  : AppColors.tokens.actionAmber.withValues(alpha: 0.45);
            }
            return states.contains(WidgetState.pressed)
                ? AppColors.tokens.actionAmberPressed
                : AppColors.tokens.actionAmber;
          }),
          foregroundColor: WidgetStateProperty.all<Color>(
            success
                ? AppColors.tokens.onNavy
                : _surfaceDisabled
                ? AppColors.muted
                : AppColors.tokens.onAmber,
          ),
          side: WidgetStateProperty.all<BorderSide>(
            _surfaceDisabled
                ? BorderSide(color: AppColors.subtle, width: 1.5)
                : BorderSide.none,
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
            if (success) ...<Widget>[
              Icon(
                Icons.check_rounded,
                size: 22,
                color: AppColors.tokens.onNavy,
              ),
              const SizedBox(width: SpacingTokens.s8),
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

/// The approved email-screen layout (06–09): 24 dp side padding, the
/// 48 x 48 back button at the start edge, the 168 x 68 wordmark,
/// then the centered 26 bold title and 15 muted subtitle, matching
/// the 412 x 915 frame (back at y=52, wordmark at y=110, title at
/// y=190 with the frame's status-bar inset). Content scrolls on
/// shorter viewports and with large fonts; real system insets apply
/// through [SafeArea].
class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    required this.title,
    required this.subtitle,
    required this.family,
    required this.backTooltip,
    required this.onBack,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final String family;
  final String backTooltip;
  final VoidCallback? onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: SpacingTokens.s24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SizedBox(height: 20),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: AuthBackButton(
                    tooltip: backTooltip,
                    onPressed: onBack,
                  ),
                ),
                const SizedBox(height: 10),
                const AuthWordmark(),
                const SizedBox(height: SpacingTokens.s12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: family,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 35 / 26,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: SpacingTokens.s4),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: family,
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    height: 22 / 15,
                    color: AppColors.muted,
                  ),
                ),
                ...children,
                const SizedBox(height: SpacingTokens.s24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Centered amber link line: an optional muted prompt, then the
/// link itself in bold underlined amber (`accentInk`, so daylight
/// stays readable; pressed reads brand-gold through the ink splash),
/// with a full 48 dp touch target around the text.
class AuthLinkLine extends StatelessWidget {
  const AuthLinkLine({
    required this.linkLabel,
    required this.family,
    required this.onTap,
    this.prompt,
    super.key,
  });

  final String? prompt;
  final String linkLabel;
  final String family;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final TextStyle promptStyle = TextStyle(
      fontFamily: family,
      fontSize: 15,
      fontWeight: FontWeight.w400,
      height: 22 / 15,
      color: AppColors.muted,
    );
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          if (prompt != null && prompt!.isNotEmpty) ...<Widget>[
            Text(prompt!, style: promptStyle),
            const SizedBox(width: 6),
          ],
          Semantics(
            link: true,
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(RadiusTokens.r8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 4,
                  vertical: 13,
                ),
                child: Text(
                  linkLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: family,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 22 / 15,
                    color: AppColors.accentInk,
                    decoration: TextDecoration.underline,
                    decorationColor: AppColors.accentInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
