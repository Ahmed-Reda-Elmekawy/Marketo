import 'package:material_ui/material_ui.dart';

/// Soft elevation used sparingly on cards, sheets and floating controls.
abstract final class AppShadows {
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(
      color: Color(0x0F0F172A),
      blurRadius: 12,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> raised = <BoxShadow>[
    BoxShadow(
      color: Color(0x240F172A),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];

  static const List<BoxShadow> sheet = <BoxShadow>[
    BoxShadow(
      color: Color(0x1F0F172A),
      blurRadius: 28,
      offset: Offset(0, -4),
    ),
  ];
}
