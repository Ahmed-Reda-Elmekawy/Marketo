/// Unified spacing system (4/8/12/16/24/32 scale): 16 screen padding,
/// 24 between sections, 12-16 inside cards, 12 product-grid gutter,
/// touch targets at least 44-48. Radii and frame dimensions from Figma.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 6;
  static const double sm = 8;
  static const double smd = 10;
  static const double md = 12;
  static const double md2 = 14;
  static const double lg = 16;
  static const double xl = 20;
  static const double xl2 = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;

  /// Side margin used on every block.
  static const double margin = 16;

  /// Radius tokens.
  static const double radius = 12;
  static const double radiusCard = 16;
  static const double radiusSheet = 22;
  static const double radiusSmall = 8;
  static const double radiusChip = 999;

  /// Sizes.
  static const double buttonHeight = 56;
  static const double inputHeight = 48;
  static const double headerHeight = 56;
  static const double chipHeight = 40;
  static const double tabBarHeight = 92;
  static const double statusBarHeight = 44;
  static const double bottomSafe = 34;
  static const double gridGutter = 12;
  static const double cardWidth = 169;
}
