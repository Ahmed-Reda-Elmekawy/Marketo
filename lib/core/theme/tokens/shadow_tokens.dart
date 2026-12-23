import 'package:material_ui/material_ui.dart';

/// The two shadows from docs/design/UI_SPEC.md.
abstract final class MarketoShadow {
  /// card: 0 2px 8px rgba(15,23,42,.06)
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(
      color: Color(0x0F0F172A),
      offset: Offset(0, 2),
      blurRadius: 8,
    ),
  ];

  /// raised: 0 8px 24px rgba(15,23,42,.14)
  static const List<BoxShadow> raised = <BoxShadow>[
    BoxShadow(
      color: Color(0x240F172A),
      offset: Offset(0, 8),
      blurRadius: 24,
    ),
  ];
}
