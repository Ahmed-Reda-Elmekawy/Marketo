import 'package:material_ui/material_ui.dart';

/// Marketo design tokens — the single source of truth for the visual system.
///
/// Every color, spacing step, corner radius, type step and motion duration
/// used by the app is defined here. Screens and widgets read tokens through
/// [AppColors], [AppSpacing] and `AppTheme`; they never hard-code raw values,
/// so a palette or scale change is a one-file edit.
///
/// Modes: Arabic Night is the base mode (RTL, Egyptian pound pricing).
/// Arabic Daylight, English Night and English Daylight share the same
/// layout and tokens; only the color set and text direction change.
abstract final class DesignTokens {
  /// Color tokens for the Night (dark) modes.
  static const MarketoColorTokens night = MarketoColorTokens(
    background: Color(0xFF0B1426),
    surface: Color(0xFF141E33),
    surfaceRaised: Color(0xFF1B2742),
    primaryNavy: Color(0xFF16305E),
    actionAmber: Color(0xFFFFB44A),
    actionAmberPressed: Color(0xFFF59E0B),
    brandGold: Color(0xFFF59E0B),
    onAmber: Color(0xFF1A1200),
    onNavy: Color(0xFFFFFFFF),
    text: Color(0xFFF5F7FA),
    textSoft: Color(0xFFD8DEE9),
    mutedText: Color(0xFF9AA3B2),
    subtleText: Color(0xFF7E8CA3),
    border: Color(0xFF26334F),
    softSurface: Color(0xFF1B2742),
    plate: Color(0xFF22304D),
    accentTint: Color(0xFF33260F),
    accentTintBorder: Color(0xFF5A4318),
    price: Color(0xFFFFB44A),
    discount: Color(0xFFFF8A66),
    success: Color(0xFF2FA866),
    successTint: Color(0xFF123527),
    successBorder: Color(0xFF1E5A3E),
    successInk: Color(0xFF7FD6A8),
    error: Color(0xFFE4574A),
    errorTint: Color(0xFF3A1D19),
    warning: Color(0xFFF59E0B),
    focus: Color(0xFFFFB44A),
  );

  /// Color tokens for the Daylight (light) modes.
  static const MarketoColorTokens daylight = MarketoColorTokens(
    background: Color(0xFFF8F5EF),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFFFFFFF),
    primaryNavy: Color(0xFF0B1426),
    actionAmber: Color(0xFFF6A528),
    actionAmberPressed: Color(0xFFD98A12),
    brandGold: Color(0xFFB45309),
    onAmber: Color(0xFF1A1200),
    onNavy: Color(0xFFFFFFFF),
    text: Color(0xFF111827),
    textSoft: Color(0xFF2B3648),
    mutedText: Color(0xFF5B6B82),
    subtleText: Color(0xFF71809A),
    border: Color(0xFFE5E0D5),
    softSurface: Color(0xFFF1ECE1),
    plate: Color(0xFFF1ECE1),
    accentTint: Color(0xFFFFF3E0),
    accentTintBorder: Color(0xFFF3D9AE),
    price: Color(0xFFB45309),
    discount: Color(0xFFC2410C),
    success: Color(0xFF147A45),
    successTint: Color(0xFFE7F5EC),
    successBorder: Color(0xFFBFE3CF),
    successInk: Color(0xFF0B5C36),
    error: Color(0xFFD92D20),
    errorTint: Color(0xFFFEF1F0),
    warning: Color(0xFFB54708),
    focus: Color(0xFFB45309),
  );

  static MarketoColorTokens colorsFor(Brightness brightness) =>
      brightness == Brightness.dark ? night : daylight;
}

/// Semantic color roles. Widgets use roles (surface, mutedText, price),
/// never raw hex values, so both themes stay consistent by construction.
class MarketoColorTokens {
  const MarketoColorTokens({
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.primaryNavy,
    required this.actionAmber,
    required this.actionAmberPressed,
    required this.brandGold,
    required this.onAmber,
    required this.onNavy,
    required this.text,
    required this.textSoft,
    required this.mutedText,
    required this.subtleText,
    required this.border,
    required this.softSurface,
    required this.plate,
    required this.accentTint,
    required this.accentTintBorder,
    required this.price,
    required this.discount,
    required this.success,
    required this.successTint,
    required this.successBorder,
    required this.successInk,
    required this.error,
    required this.errorTint,
    required this.warning,
    required this.focus,
  });

  /// Page background: deep navy at night, warm ivory in daylight.
  final Color background;

  /// Card and sheet surface.
  final Color surface;

  /// Raised surface (menus, snack bars, elevated cards).
  final Color surfaceRaised;

  /// Brand navy, used for the daylight wordmark and navy surfaces.
  final Color primaryNavy;

  /// Primary call-to-action amber. Always paired with [onAmber] text.
  final Color actionAmber;
  final Color actionAmberPressed;

  /// Golden cart / star / highlight gold. Not used for daylight body text.
  final Color brandGold;

  /// Text and icons placed on [actionAmber].
  final Color onAmber;

  /// Text and icons placed on navy surfaces.
  final Color onNavy;

  final Color text;
  final Color textSoft;
  final Color mutedText;
  final Color subtleText;
  final Color border;
  final Color softSurface;
  final Color plate;
  final Color accentTint;
  final Color accentTintBorder;

  /// Price color, kept at WCAG AA contrast on [surface] in both modes.
  final Color price;

  /// Discount badges and savings highlights only.
  final Color discount;

  final Color success;
  final Color successTint;
  final Color successBorder;
  final Color successInk;
  final Color error;
  final Color errorTint;
  final Color warning;

  /// Keyboard / input focus ring.
  final Color focus;
}

/// Spacing scale (logical pixels). Layout rhythm: 16 screen padding,
/// 24 between sections, 12–16 inside cards, 12 product-grid gutter.
abstract final class SpacingTokens {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s48 = 48;
  static const double s64 = 64;

  static const double screenPadding = s16;
  static const double sectionGap = s24;
  static const double gridGutter = s12;

  /// Minimum touch target height for buttons and list rows.
  static const double touchTarget = 48;
}

/// Corner-radius scale.
abstract final class RadiusTokens {
  static const double r8 = 8;
  static const double r12 = 12;
  static const double r16 = 16;
  static const double r20 = 20;
  static const double r24 = 24;

  /// Fully rounded (chips, pills, badges).
  static const double pill = 999;
}

/// Typography: Cairo for Arabic, Inter for English and numerals.
/// The scale mirrors the design file (Display/Heading/Title/Body/Caption).
abstract final class TypographyTokens {
  static const String arabicFamily = 'Cairo';
  static const String englishFamily = 'Inter';

  static String familyFor(Locale locale) =>
      locale.languageCode == 'ar' ? arabicFamily : englishFamily;

  static const double displaySize = 32;
  static const double heading1Size = 24;
  static const double heading2Size = 20;
  static const double titleSize = 16;
  static const double bodySize = 16;
  static const double bodySmallSize = 13;
  static const double captionSize = 12;
}

/// Brand assets, exported from the approved design file as-is.
///
/// The splash lockup is assembled from the designer's own pieces (halo
/// rings, realistic phone, golden cart, brush wordmark) at the exact
/// positions and sizes from the approved splash frame, so the app matches
/// the design pixel for pixel. Only the rings and wordmark change between
/// Night and Daylight; the phone and cart are identical in both.
abstract final class BrandAssets {
  static const String phoneMark = 'assets/branding/phone_mark.png';
  static const String wordmarkNight = 'assets/branding/wordmark_night.png';
  static const String wordmarkDaylight =
      'assets/branding/wordmark_daylight.png';

  static String wordmarkFor(Brightness brightness) =>
      brightness == Brightness.dark ? wordmarkNight : wordmarkDaylight;

  static const String splashHaloOuterNight =
      'assets/branding/splash_halo_outer_night.svg';
  static const String splashHaloInnerNight =
      'assets/branding/splash_halo_inner_night.svg';
  static const String splashHaloOuterDaylight =
      'assets/branding/splash_halo_outer_daylight.svg';
  static const String splashHaloInnerDaylight =
      'assets/branding/splash_halo_inner_daylight.svg';

  static String splashHaloOuterFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? splashHaloOuterNight
      : splashHaloOuterDaylight;

  static String splashHaloInnerFor(Brightness brightness) =>
      brightness == Brightness.dark
      ? splashHaloInnerNight
      : splashHaloInnerDaylight;

  static const String splashPhoneHandset =
      'assets/branding/splash_phone_handset.svg';
  static const String splashPhoneDisplay =
      'assets/branding/splash_phone_display.svg';
  static const String splashPhoneEarpiece =
      'assets/branding/splash_phone_earpiece.svg';
  static const String splashPhoneCart = 'assets/branding/splash_phone_cart.svg';
  static const String splashPhoneHomeButton =
      'assets/branding/splash_phone_home_button.svg';
}

/// Product photos for the approved three-step onboarding guide.
///
/// Real catalog photos, bundled as assets so the guide renders instantly
/// offline on first run: the Bazooka Giant Bubble Gun
/// (product.template 1838), the Astronaut Projector (2723) and the LED
/// Star Curtain Lights (2000), downloaded from
/// `marketo.odoo.com/web/image/product.template/<id>/image_1024`.
/// The photos carry no prices or offers, so they can be swapped
/// periodically without copy changes. They are never mirrored in RTL.
abstract final class OnboardingAssets {
  static const String discoverBubbleGun =
      'assets/onboarding/discover_bubble_gun.webp';
  static const String detailsAstronautProjector =
      'assets/onboarding/details_astronaut_projector.webp';
  static const String basketStarCurtain =
      'assets/onboarding/basket_star_curtain.webp';

  static const List<String> all = <String>[
    discoverBubbleGun,
    detailsAstronautProjector,
    basketStarCurtain,
  ];
}

/// Artwork for the approved verify-email screen (section 2030:1280).
///
/// The delivery-parcel photo from the approved frame, exported as-is
/// and bundled so the screen renders instantly offline. It is never
/// mirrored in RTL and carries no text, price or offer.
abstract final class VerifyEmailAssets {
  static const String parcel = 'assets/auth/verify_email_parcel.webp';
}

/// Motion tokens. The app is calm by default: short, single, ease-out
/// transitions, and nothing loops or blocks navigation.
abstract final class MotionTokens {
  /// One gentle fade for the splash amber dot.
  static const Duration splashDotFade = Duration(milliseconds: 220);

  /// Loading copy appears only when startup is still blocked after this.
  static const Duration splashLoadingDelay = Duration(milliseconds: 700);

  /// Brand moment on the splash: long enough to read the MARKETO
  /// wordmark clearly. Navigation waits for whichever finishes last,
  /// this hold or real startup work, never for the two added together,
  /// so a slow startup is never delayed further by the hold.
  static const Duration splashBrandHold = Duration(milliseconds: 2200);

  /// One calm cross-fade/slide between onboarding steps. Skipped when
  /// reduced motion is on.
  static const Duration onboardingStepTransition = Duration(milliseconds: 280);

  static const Curve easeOut = Cubic(0.2, 0, 0, 1);
}
