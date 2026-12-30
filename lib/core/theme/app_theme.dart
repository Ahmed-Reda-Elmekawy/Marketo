import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'design_tokens.dart';
import 'app_spacing.dart';

/// Daylight (warm ivory) and Night (deep navy) themes built from
/// [DesignTokens]: Cairo for Arabic, Inter for English. Arabic Night
/// is the base mode; amber is the action color in both themes.
abstract final class AppTheme {
  static const String _cairo = TypographyTokens.arabicFamily;
  static const String _inter = TypographyTokens.englishFamily;

  static String fontFamilyFor(Locale locale) =>
      locale.languageCode == 'ar' ? _cairo : _inter;

  static TextStyle text(
    Locale locale, {
    double size = 13,
    FontWeight weight = FontWeight.w600,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return TextStyle(
      fontFamily: fontFamilyFor(locale),
      fontSize: size,
      fontWeight: weight,
      color: color ?? AppColors.ink,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData light(Locale locale) => _build(locale, Brightness.light);

  static ThemeData dark(Locale locale) => _build(locale, Brightness.dark);

  static ThemeData _build(Locale locale, Brightness brightness) {
    final String family = fontFamilyFor(locale);
    final ColorScheme scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: brightness,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: AppColors.tokens.onAmber,
          secondary: AppColors.accent,
          onSecondary: AppColors.tokens.onAmber,
          surface: AppColors.background,
          onSurface: AppColors.ink,
          error: AppColors.error,
          outline: AppColors.border,
        );

    final TextTheme apply =
        (brightness == Brightness.dark
                ? Typography.material2021().white
                : Typography.material2021().black)
            .apply(
              fontFamily: family,
              bodyColor: AppColors.ink,
              displayColor: AppColors.ink,
            );

    final TextTheme textTheme = apply.copyWith(
      displayLarge: apply.displayLarge?.copyWith(
        fontFamily: family,
        fontSize: 30,
        fontWeight: FontWeight.w900,
        height: 1.3,
      ),
      headlineMedium: apply.headlineMedium?.copyWith(
        fontFamily: family,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        height: 1.4,
      ),
      headlineSmall: apply.headlineSmall?.copyWith(
        fontFamily: family,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
      titleMedium: apply.titleMedium?.copyWith(
        fontFamily: family,
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
      bodyLarge: apply.bodyLarge?.copyWith(
        fontFamily: family,
        fontSize: 15,
        fontWeight: FontWeight.w500,
        height: 1.5,
      ),
      bodyMedium: apply.bodyMedium?.copyWith(
        fontFamily: family,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.5,
      ),
      bodySmall: apply.bodySmall?.copyWith(
        fontFamily: family,
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.5,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: family,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.background,
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: text(locale, size: 18, weight: FontWeight.w700),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
          side: BorderSide(color: AppColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.tokens.onAmber,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: Colors.white,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          textStyle: text(
            locale,
            size: 14.5,
            weight: FontWeight.w700,
            color: AppColors.tokens.onAmber,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.ink,
          backgroundColor: AppColors.card,
          minimumSize: const Size.fromHeight(AppSpacing.buttonHeight),
          side: BorderSide(color: AppColors.border, width: 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radius),
          ),
          textStyle: text(locale, size: 14.5, weight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.accent,
          textStyle: text(
            locale,
            size: 12.5,
            weight: FontWeight.w700,
            color: AppColors.accent,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.card,
        hintStyle: text(
          locale,
          size: 12.5,
          weight: FontWeight.w500,
          color: AppColors.muted,
        ),
        labelStyle: text(
          locale,
          size: 13,
          weight: FontWeight.w500,
          color: AppColors.muted,
        ),
        prefixIconColor: AppColors.muted,
        suffixIconColor: AppColors.muted,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
        ).copyWith(top: 12, bottom: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: AppColors.tokens.focus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        errorStyle: text(
          locale,
          size: 10.5,
          weight: FontWeight.w600,
          color: AppColors.error,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: AppColors.border,
        space: 1,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.raised,
        contentTextStyle: text(
          locale,
          size: 12.5,
          weight: FontWeight.w600,
          color: AppColors.ink,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: text(locale, size: 16, weight: FontWeight.w800),
        contentTextStyle: text(
          locale,
          size: 12.5,
          weight: FontWeight.w600,
          color: AppColors.muted,
          height: 1.6,
        ),
      ),
    );
  }
}
