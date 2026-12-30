import 'package:material_ui/material_ui.dart';

import '../../domain/entities/category.dart';

/// Per-category icon and tint, matching the Figma category tiles.
abstract final class CategoryStyle {
  static IconData iconFor(Category category) {
    final String id = '${category.id} ${category.nameEn} ${category.nameAr}'.toLowerCase();
    if (id.contains('electronic') || id.contains('إلكترون')) {
      return Icons.headphones_rounded;
    }
    if (id.contains('cloth') || id.contains('fashion') || id.contains('ملابس')) {
      return Icons.checkroom_rounded;
    }
    if (id.contains('entertainment') || id.contains('ترفيه')) {
      return Icons.sports_esports_rounded;
    }
    if (id.contains('beauty') || id.contains('health') || id.contains('جمال') || id.contains('صحة')) {
      return Icons.spa_rounded;
    }
    if (id.contains('home') || id.contains('منزل')) {
      return Icons.home_rounded;
    }
    return Icons.grid_view_rounded;
  }

  /// Soft tinted plate behind the category icon (dark-mode friendly).
  static Color tintFor(Category category) {
    final String id = '${category.id} ${category.nameEn} ${category.nameAr}'.toLowerCase();
    if (id.contains('electronic') || id.contains('إلكترون')) {
      return const Color(0xFF173A2E);
    }
    if (id.contains('cloth') || id.contains('fashion') || id.contains('ملابس')) {
      return const Color(0xFF3A241B);
    }
    if (id.contains('entertainment') || id.contains('ترفيه')) {
      return const Color(0xFF2A2440);
    }
    if (id.contains('beauty') || id.contains('health') || id.contains('جمال') || id.contains('صحة')) {
      return const Color(0xFF33202E);
    }
    if (id.contains('home') || id.contains('منزل')) {
      return const Color(0xFF33301C);
    }
    return const Color(0xFF22332B);
  }

  static Color iconColorFor(Category category) {
    final String id = '${category.id} ${category.nameEn} ${category.nameAr}'.toLowerCase();
    if (id.contains('electronic') || id.contains('إلكترون')) {
      return const Color(0xFF4CC79A);
    }
    if (id.contains('cloth') || id.contains('fashion') || id.contains('ملابس')) {
      return const Color(0xFFFF8A5C);
    }
    if (id.contains('entertainment') || id.contains('ترفيه')) {
      return const Color(0xFFB3A6F2);
    }
    if (id.contains('beauty') || id.contains('health') || id.contains('جمال') || id.contains('صحة')) {
      return const Color(0xFFF0A6C8);
    }
    if (id.contains('home') || id.contains('منزل')) {
      return const Color(0xFFE8D28A);
    }
    return const Color(0xFFA8B8AE);
  }
}
