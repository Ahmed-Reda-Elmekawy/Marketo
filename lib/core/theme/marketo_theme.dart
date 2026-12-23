import 'package:material_ui/material_ui.dart';

import 'tokens/color_tokens.dart';
import 'tokens/radius_tokens.dart';
import 'tokens/typography_tokens.dart';

/// ThemeData built from the tokens only.
///
/// The light theme is complete. There is no dark theme yet: the design spec
/// carries a single palette, and a dark set has to come from design before it
/// can be built here.
abstract final class MarketoTheme {
  static ThemeData light() {
    const MarketoColorTokens colors = MarketoColorTokens.light;

    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: colors.ink,
      brightness: Brightness.light,
    ).copyWith(
      primary: colors.ink,
      onPrimary: colors.onInk,
      secondary: colors.accent,
      surface: colors.surface,
      error: colors.error,
      outline: colors.border,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: MarketoTypography.fontFamily,
      scaffoldBackgroundColor: colors.background,
      textTheme: MarketoTypography.textTheme.apply(
        bodyColor: colors.ink,
        displayColor: colors.ink,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.background,
        foregroundColor: colors.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MarketoRadius.card),
          side: BorderSide(color: colors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MarketoRadius.field),
          borderSide: BorderSide(color: colors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MarketoRadius.field),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MarketoRadius.field),
          borderSide: BorderSide(color: colors.ink, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MarketoRadius.field),
          borderSide: BorderSide(color: colors.error),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surface,
        selectedColor: colors.ink,
        side: BorderSide(color: colors.border),
        shape: const StadiumBorder(),
        labelStyle: MarketoTypography.small.copyWith(color: colors.ink),
      ),
      dividerTheme: DividerThemeData(color: colors.border, space: 1),
    );
  }
}
