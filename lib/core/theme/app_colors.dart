import 'package:material_ui/material_ui.dart';

/// Brand palette from Figma "Marketo Colors" variables (Light + Dark).
/// Base mode is Arabic RTL dark with Egyptian pound pricing; light is a warm
/// cream theme. Values are applied for the active brightness before the app
/// builds so every screen reads the same palette. Contrast follows WCAG AA
/// for body text in both modes; coral is reserved for discounts/highlights.
abstract final class AppColors {
  static bool isDark = true;

  static Color primary = const Color(0xFF146B50);
  static Color emerald = const Color(0xFF12805F);
  static Color emeraldSoft = const Color(0xFF1E4A3C);
  static Color ink = const Color(0xFFF2F5F0);
  static Color inkSoft = const Color(0xFFD8E2DA);
  static Color accent = const Color(0xFFFF8A5C);
  static Color accentPressed = const Color(0xFFC94A1E);
  static Color accentTint = const Color(0xFF3A241B);
  static Color accentTintBorder = const Color(0xFF5A3626);
  static Color accentInk = const Color(0xFFFFB894);
  static Color background = const Color(0xFF14302A);
  static Color card = const Color(0xFF1C3E35);
  static Color raised = const Color(0xFF23493E);
  static Color border = const Color(0xFF356354);
  static Color muted = const Color(0xFFB7C9BE);
  static Color subtle = const Color(0xFF93AC9E);
  static Color soft = const Color(0xFF23493E);
  static Color plate = const Color(0xFF2A5548);
  static Color success = const Color(0xFF1E8A57);
  static Color successDark = const Color(0xFF2FA866);
  static Color successTint = const Color(0xFF123527);
  static Color successBorder = const Color(0xFF1E5A3E);
  static Color successInk = const Color(0xFF7FD6A8);
  static Color error = const Color(0xFFE4574A);
  static Color errorTint = const Color(0xFF3A1D19);
  static Color warning = const Color(0xFFD98A2B);
  static Color star = const Color(0xFFF5B544);
  static Color scrim = const Color(0xB3000000);
  static const Color white = Color(0xFFFFFFFF);

  /// Switches every token to the Figma Light or Dark values.
  static void applyBrightness(Brightness brightness) {
    isDark = brightness == Brightness.dark;
    if (isDark) {
      primary = const Color(0xFF146B50);
      emerald = const Color(0xFF12805F);
      emeraldSoft = const Color(0xFF1E4A3C);
      ink = const Color(0xFFF2F5F0);
      inkSoft = const Color(0xFFD8E2DA);
      accent = const Color(0xFFFF8A5C);
      accentPressed = const Color(0xFFC94A1E);
      accentTint = const Color(0xFF3A241B);
      accentTintBorder = const Color(0xFF5A3626);
      accentInk = const Color(0xFFFFB894);
      background = const Color(0xFF14302A);
      card = const Color(0xFF1C3E35);
      raised = const Color(0xFF23493E);
      border = const Color(0xFF356354);
      muted = const Color(0xFFB7C9BE);
      subtle = const Color(0xFF93AC9E);
      soft = const Color(0xFF23493E);
      plate = const Color(0xFF2A5548);
      success = const Color(0xFF1E8A57);
      successDark = const Color(0xFF2FA866);
      successTint = const Color(0xFF123527);
      successBorder = const Color(0xFF1E5A3E);
      successInk = const Color(0xFF7FD6A8);
      error = const Color(0xFFE4574A);
      errorTint = const Color(0xFF3A1D19);
      warning = const Color(0xFFD98A2B);
    } else {
      primary = const Color(0xFF0B3D2E);
      emerald = const Color(0xFF0E7A5F);
      emeraldSoft = const Color(0xFFE3F2EC);
      ink = const Color(0xFF14201B);
      inkSoft = const Color(0xFF2E4038);
      accent = const Color(0xFFFF6B35);
      accentPressed = const Color(0xFFE0521F);
      accentTint = const Color(0xFFFFF1EA);
      accentTintBorder = const Color(0xFFFFD9C7);
      accentInk = const Color(0xFFB23C12);
      background = const Color(0xFFFAF7F2);
      card = const Color(0xFFFFFFFF);
      raised = const Color(0xFFFFFFFF);
      border = const Color(0xFFE4DED2);
      muted = const Color(0xFF64736B);
      subtle = const Color(0xFF7A8A81);
      soft = const Color(0xFFF1EDE6);
      plate = const Color(0xFFF1EDE6);
      success = const Color(0xFF178A50);
      successDark = const Color(0xFF0E7A5F);
      successTint = const Color(0xFFE7F5EC);
      successBorder = const Color(0xFFBFE3CF);
      successInk = const Color(0xFF0B5C36);
      error = const Color(0xFFD92D20);
      errorTint = const Color(0xFFFEF1F0);
      warning = const Color(0xFFB54708);
    }
  }
}
