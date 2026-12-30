import 'design_tokens.dart';

/// Spacing and sizing used across screens, backed by [SpacingTokens] and
/// [RadiusTokens] so the scale is edited in one place (`design_tokens.dart`).
abstract final class AppSpacing {
  static const double xxs = SpacingTokens.s4;
  static const double xs = 6;
  static const double sm = SpacingTokens.s8;
  static const double smd = 10;
  static const double md = SpacingTokens.s12;
  static const double md2 = 14;
  static const double lg = SpacingTokens.s16;
  static const double xl = 20;
  static const double xl2 = SpacingTokens.s24;
  static const double xxl = SpacingTokens.s32;
  static const double xxxl = 40;
  static const double huge = SpacingTokens.s48;
  static const double huge2 = SpacingTokens.s64;

  /// Side margin used on every block.
  static const double margin = SpacingTokens.screenPadding;

  /// Radius tokens.
  static const double radius = RadiusTokens.r12;
  static const double radiusCard = RadiusTokens.r16;
  static const double radiusSheet = 22;
  static const double radiusSmall = RadiusTokens.r8;
  static const double radiusLarge = RadiusTokens.r24;
  static const double radiusChip = RadiusTokens.pill;

  /// Sizes.
  static const double buttonHeight = 56;
  static const double inputHeight = SpacingTokens.touchTarget;
  static const double headerHeight = 56;
  static const double chipHeight = 40;
  static const double tabBarHeight = 92;
  static const double statusBarHeight = 44;
  static const double bottomSafe = 34;
  static const double gridGutter = SpacingTokens.gridGutter;
  static const double cardWidth = 169;
}
