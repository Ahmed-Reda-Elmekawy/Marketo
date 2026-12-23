import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/app_header.dart';

/// Category filter chip (34 pt pill). The icon is optional so the home row
/// can stay text-only like the frames.
class CategoryChip extends StatelessWidget {
  const CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: FilterPill(
        label: label,
        selected: selected,
        onTap: onTap,
        icon: icon,
      ),
    );
  }
}
