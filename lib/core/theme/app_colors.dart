import 'package:material_ui/material_ui.dart';

/// Brand palette: Figma "Marketo Colors" variables, Dark mode (the base
/// mode: Arabic RTL, Egyptian pound). Light values live in the Figma file.
abstract final class AppColors {
  /// primary/deep-green (Dark)
  static const Color primary = Color(0xFF146B50);

  /// primary/emerald (Dark)
  static const Color emerald = Color(0xFF12805F);

  /// primary/emerald-soft (Dark)
  static const Color emeraldSoft = Color(0xFF173A2E);

  /// text/ink (Dark)
  static const Color ink = Color(0xFFF2F5F0);
  static const Color inkSoft = Color(0xFFD8E2DA);

  /// accent/coral (Dark) — discount and highlights only
  static const Color accent = Color(0xFFFF8A5C);

  /// accent/coral-dark (Dark)
  static const Color accentPressed = Color(0xFFC94A1E);

  /// accent/soft-plate (Dark)
  static const Color accentTint = Color(0xFF3A241B);
  static const Color accentTintBorder = Color(0xFF5A3626);
  static const Color accentInk = Color(0xFFFFB894);

  /// surface/background (Dark)
  static const Color background = Color(0xFF0C1512);

  /// surface/white (Dark)
  static const Color card = Color(0xFF15211C);
  static const Color raised = Color(0xFF1B2A23);

  /// border/default (Dark)
  static const Color border = Color(0xFF2C3E35);

  /// text/muted (Dark)
  static const Color muted = Color(0xFFA8B8AE);
  static const Color subtle = Color(0xFF7E9185);
  static const Color soft = Color(0xFF1B2A23);

  /// surface/image-plate (Dark)
  static const Color plate = Color(0xFF22332B);

  /// status/success (Dark)
  static const Color success = Color(0xFF1E8A57);
  static const Color successDark = Color(0xFF2FA866);

  /// status/success-tint (Dark)
  static const Color successTint = Color(0xFF123527);
  static const Color successBorder = Color(0xFF1E5A3E);
  static const Color successInk = Color(0xFF7FD6A8);

  /// status/error (Dark)
  static const Color error = Color(0xFFE4574A);

  /// status/error-tint (Dark)
  static const Color errorTint = Color(0xFF3A1D19);

  /// status/warning (Dark)
  static const Color warning = Color(0xFFD98A2B);
  static const Color star = Color(0xFFF5B544);
  static const Color scrim = Color(0xB3000000);
  static const Color white = Color(0xFFFFFFFF);
}
