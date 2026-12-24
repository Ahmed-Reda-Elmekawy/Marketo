import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// Light theme: Cairo for Arabic, Inter for English, radii and button sizes
/// from the design tokens.
abstract final class AppTheme {
  static const String _cairo = 'Cairo';
  static const String _inter = 'Inter';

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
      color: color ?? AppColors.ink,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
    );
  }

  static ThemeData light(Locale locale) {
    final String family = fontFamilyFor(locale);
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: AppColors.ink,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.ink,
      onPrimary: Colors.white,
      secondary: AppColors.accent,
      onSecondary: Colors.white,
      surface: AppColors.background,
      onSurface: AppColors.ink,
      error: AppColors.error,
      outline: AppColors.border,
    );

    final TextTheme apply = Typography.material2021().black.apply(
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
          backgroundColor: AppColors.ink,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Color(0xFFCBD5E1),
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
            color: Colors.white,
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
        contentPadding: const EdgeInsets.symmetric(horizontal: 14)
            .copyWith(top: 12, bottom: 12),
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
          borderSide: BorderSide(color: AppColors.accent, width: 1.5),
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
        backgroundColor: AppColors.ink,
        contentTextStyle: text(
          locale,
          size: 12.5,
          weight: FontWeight.w600,
          color: Colors.white,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radius),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSpacing.radiusSheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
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


  /// Dark theme: the same navy and orange identity on a deep navy surface.
  static ThemeData dark(Locale locale) {
    final ThemeData base = light(locale);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      canvasColor: AppColors.card,
      colorScheme: base.colorScheme.copyWith(
        brightness: Brightness.dark,
        surface: AppColors.card,
        onSurface: AppColors.ink,
        primary: AppColors.accent,
        onPrimary: Colors.white,
        outline: AppColors.border,
      ),
    );
  }
}
