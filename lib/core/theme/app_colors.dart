import 'package:material_ui/material_ui.dart';

import 'design_tokens.dart';

/// Active palette, resolved from [DesignTokens] for the current brightness.
///
/// Widgets read these semantic roles; the values themselves live in
/// `design_tokens.dart`, so re-theming the whole app means editing that
/// one file. Arabic Night is the base mode; Daylight is warm ivory with
/// the same amber action color. Contrast follows WCAG AA for body text
/// and prices in both modes.
abstract final class AppColors {
  static bool isDark = true;

  /// The token set currently applied. Prefer reading roles below.
  static MarketoColorTokens tokens = DesignTokens.night;

  static Color primary = tokens.actionAmber;
  static Color emerald = tokens.brandGold;
  static Color emeraldSoft = tokens.accentTint;
  static Color ink = tokens.text;
  static Color inkSoft = tokens.textSoft;
  static Color accent = tokens.actionAmber;
  static Color accentPressed = tokens.actionAmberPressed;
  static Color accentTint = tokens.accentTint;
  static Color accentTintBorder = tokens.accentTintBorder;
  static Color accentInk = tokens.price;
  static Color background = tokens.background;
  static Color card = tokens.surface;
  static Color raised = tokens.surfaceRaised;
  static Color border = tokens.border;
  static Color muted = tokens.mutedText;
  static Color subtle = tokens.subtleText;
  static Color soft = tokens.softSurface;
  static Color plate = tokens.plate;
  static Color success = tokens.success;
  static Color successDark = tokens.success;
  static Color successTint = tokens.successTint;
  static Color successBorder = tokens.successBorder;
  static Color successInk = tokens.successInk;
  static Color error = tokens.error;
  static Color errorTint = tokens.errorTint;
  static Color warning = tokens.warning;
  static Color star = tokens.brandGold;
  static Color scrim = const Color(0xB3000000);
  static const Color white = Color(0xFFFFFFFF);

  /// Switches every role to the Night or Daylight token set. Called by the
  /// app shell before building, so all screens share one palette.
  static void applyBrightness(Brightness brightness) {
    isDark = brightness == Brightness.dark;
    tokens = DesignTokens.colorsFor(brightness);
    primary = tokens.actionAmber;
    emerald = tokens.brandGold;
    emeraldSoft = tokens.accentTint;
    ink = tokens.text;
    inkSoft = tokens.textSoft;
    accent = tokens.actionAmber;
    accentPressed = tokens.actionAmberPressed;
    accentTint = tokens.accentTint;
    accentTintBorder = tokens.accentTintBorder;
    accentInk = tokens.price;
    background = tokens.background;
    card = tokens.surface;
    raised = tokens.surfaceRaised;
    border = tokens.border;
    muted = tokens.mutedText;
    subtle = tokens.subtleText;
    soft = tokens.softSurface;
    plate = tokens.plate;
    success = tokens.success;
    successDark = tokens.success;
    successTint = tokens.successTint;
    successBorder = tokens.successBorder;
    successInk = tokens.successInk;
    error = tokens.error;
    errorTint = tokens.errorTint;
    warning = tokens.warning;
    star = tokens.brandGold;
  }
}
