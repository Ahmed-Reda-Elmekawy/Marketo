import 'package:material_ui/material_ui.dart';

/// Colour roles, taken from the brand table in docs/design/UI_SPEC.md.
///
/// Values are the ones in the spec as built; nothing here is a guess. The dark
/// set is not defined yet because the spec only carries the light palette, so
/// [dark] is deliberately absent until those values arrive.
class MarketoColorTokens {
  const MarketoColorTokens({
    required this.ink,
    required this.accent,
    required this.background,
    required this.surface,
    required this.border,
    required this.mutedText,
    required this.success,
    required this.successTint,
    required this.error,
    required this.errorTint,
    required this.onInk,
  });

  final Color ink;
  final Color accent;
  final Color background;
  final Color surface;
  final Color border;
  final Color mutedText;
  final Color success;
  final Color successTint;
  final Color error;
  final Color errorTint;
  final Color onInk;

  static const MarketoColorTokens light = MarketoColorTokens(
    ink: Color(0xFF0F172A),
    accent: Color(0xFFFF6B35),
    background: Color(0xFFF8FAFC),
    surface: Color(0xFFFFFFFF),
    border: Color(0xFFE2E8F0),
    mutedText: Color(0xFF64748B),
    success: Color(0xFF16A34A),
    successTint: Color(0xFFECFDF5),
    error: Color(0xFFDC2626),
    errorTint: Color(0xFFFEF2F2),
    onInk: Color(0xFFFFFFFF),
  );
}
