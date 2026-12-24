import 'package:material_ui/material_ui.dart';

/// Brand palette. Every colour is read through a getter so switching the
/// theme repaints the whole app: the light palette is the design's slate and
/// white, the dark one keeps the same navy and orange identity instead of a
/// flat black.
abstract final class AppColors {
  static bool _dark = false;

  /// Called by the theme cubit before the tree rebuilds.
  static void useDark(bool value) => _dark = value;

  static bool get isDark => _dark;

  static Color _pick(Color light, Color dark) => _dark ? dark : light;

  static Color get ink =>
      _pick(const Color(0xFF0F172A), const Color(0xFFF1F5F9));
  static Color get inkSoft =>
      _pick(const Color(0xFF1E293B), const Color(0xFFE2E8F0));
  static Color get accent => const Color(0xFFFF6B35);
  static Color get accentPressed => const Color(0xFFE85A26);
  static Color get accentTint =>
      _pick(const Color(0xFFFFF1EA), const Color(0xFF2E1A12));
  static Color get accentTintBorder =>
      _pick(const Color(0xFFFFD8C7), const Color(0xFF4A2A1C));
  static Color get accentInk =>
      _pick(const Color(0xFF9A3412), const Color(0xFFFFB59A));
  static Color get background =>
      _pick(const Color(0xFFF8FAFC), const Color(0xFF0B1220));
  static Color get card =>
      _pick(const Color(0xFFFFFFFF), const Color(0xFF111A2B));
  static Color get raised =>
      _pick(const Color(0xFFFFFFFF), const Color(0xFF16233A));
  static Color get border =>
      _pick(const Color(0xFFE2E8F0), const Color(0xFF243349));
  static Color get muted =>
      _pick(const Color(0xFF64748B), const Color(0xFF94A3B8));
  static Color get subtle =>
      _pick(const Color(0xFF94A3B8), const Color(0xFF7C8AA0));
  static Color get soft =>
      _pick(const Color(0xFFF1F5F9), const Color(0xFF16233A));
  static Color get plate =>
      _pick(const Color(0xFFE9EEF4), const Color(0xFF1B2A42));
  static Color get success =>
      _pick(const Color(0xFF16A34A), const Color(0xFF34D399));
  static Color get successDark =>
      _pick(const Color(0xFF166534), const Color(0xFF34D399));
  static Color get successTint =>
      _pick(const Color(0xFFECFDF5), const Color(0xFF10291F));
  static Color get successBorder =>
      _pick(const Color(0xFFBBF7D0), const Color(0xFF1E5B44));
  static Color get successInk =>
      _pick(const Color(0xFF065F46), const Color(0xFF6EE7B7));
  static Color get error =>
      _pick(const Color(0xFFDC2626), const Color(0xFFF87171));
  static Color get errorTint =>
      _pick(const Color(0xFFFEF2F2), const Color(0xFF2A1414));
  static Color get warning =>
      _pick(const Color(0xFFF59E0B), const Color(0xFFFBBF24));
  static Color get star => _pick(const Color(0xFFF59E0B), const Color(0xFFFBBF24));
  static Color get scrim =>
      _pick(const Color(0x730F172A), const Color(0xB30B1220));
  static Color get white => const Color(0xFFFFFFFF);

  /// Filled pills and buttons that sit on the page background.
  static Color get solid =>
      _pick(const Color(0xFF0F172A), const Color(0xFF22314A));
  static Color get onSolid => const Color(0xFFFFFFFF);

  /// Disabled action fills.
  static Color get disabled =>
      _pick(const Color(0xFFCBD5E1), const Color(0xFF243349));
  static Color get onDisabled =>
      _pick(const Color(0xFFFFFFFF), const Color(0xFF94A3B8));

  static Color get galleryTop =>
      _pick(const Color(0xFFFFF7F2), const Color(0xFF16233A));
  static Color get galleryBottom =>
      _pick(const Color(0xFFFFEDE3), const Color(0xFF0F1A2B));
}
