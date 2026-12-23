import 'package:material_ui/material_ui.dart';

/// The one soft shadow used across cards and sheets.
abstract final class AppShadows {
  static const List<BoxShadow> soft = <BoxShadow>[
    BoxShadow(
      color: Color(0x140F172A),
      blurRadius: 18,
      offset: Offset(0, 6),
    ),
  ];
}
