import 'package:material_ui/material_ui.dart';

import 'tokens/color_tokens.dart';
import 'tokens/radius_tokens.dart';
import 'tokens/typography_tokens.dart';

/// ThemeData built from the tokens only.
///
/// One palette exists today. [build] takes the colour set and the brightness,
/// so a dark theme lands as one more value set in [MarketoColorTokens] with no
/// change here: the dark values are design's to provide, not ours to invent.
abstract final class MarketoTheme {
  static ThemeData light() =>
      build(MarketoColorTokens.light, Brightness.light);

  static ThemeData build(MarketoColorTokens colors, Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: colors.ink,
      brightness: brightness,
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
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.ink,
          foregroundColor: colors.onInk,
          minimumSize: const Size.fromHeight(52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MarketoRadius.button),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(MarketoRadius.sheet),
          ),
        ),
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
