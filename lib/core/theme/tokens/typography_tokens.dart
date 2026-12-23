import 'package:material_ui/material_ui.dart';

/// Cairo text scale from docs/design/UI_SPEC.md:
/// H1 30/900, H2 22/800, H3 18/700, Body 15/500, Small 13/600, Caption 11/600.
abstract final class MarketoTypography {
  static const String fontFamily = 'Cairo';

  static const TextStyle h1 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w900,
    height: 1.2,
  );

  static const TextStyle h2 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w800,
    height: 1.25,
  );

  static const TextStyle h3 = TextStyle(
    fontFamily: fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static const TextStyle small = TextStyle(
    fontFamily: fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.4,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.3,
  );

  static TextTheme get textTheme => const TextTheme(
        headlineLarge: h1,
        headlineMedium: h2,
        titleMedium: h3,
        bodyMedium: body,
        labelLarge: small,
        labelSmall: caption,
      );
}
