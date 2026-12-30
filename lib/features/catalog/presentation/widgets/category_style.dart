import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/category.dart';

/// Per-category icon and tint, matching the Figma category tiles.
abstract final class CategoryStyle {
  static IconData iconFor(Category category) {
    final String id = '${category.id} ${category.nameEn} ${category.nameAr}'
        .toLowerCase();
    if (id.contains('electronic') || id.contains('إلكترون')) {
      return Icons.headphones_rounded;
    }
    if (id.contains('cloth') ||
        id.contains('fashion') ||
        id.contains('ملابس')) {
      return Icons.checkroom_rounded;
    }
    if (id.contains('entertainment') || id.contains('ترفيه')) {
      return Icons.sports_esports_rounded;
    }
    if (id.contains('beauty') ||
        id.contains('health') ||
        id.contains('جمال') ||
        id.contains('صحة')) {
      return Icons.spa_rounded;
    }
    if (id.contains('home') || id.contains('منزل')) {
      return Icons.home_rounded;
    }
    return Icons.grid_view_rounded;
  }

  /// Soft tinted plate behind the category icon (dark-mode friendly).
  static Color tintFor(Category category) {
    final String id = '${category.id} ${category.nameEn} ${category.nameAr}'
        .toLowerCase();
    if (id.contains('electronic') || id.contains('إلكترون')) {
      return AppColors.emeraldSoft;
    }
    if (id.contains('cloth') ||
        id.contains('fashion') ||
        id.contains('ملابس')) {
      return AppColors.isDark
          ? const Color(0xFF3A241B)
          : const Color(0xFFFFF1EA);
    }
    if (id.contains('entertainment') || id.contains('ترفيه')) {
      return AppColors.isDark
          ? const Color(0xFF2A2440)
          : const Color(0xFFECE9FA);
    }
    if (id.contains('beauty') ||
        id.contains('health') ||
        id.contains('جمال') ||
        id.contains('صحة')) {
      return AppColors.isDark
          ? const Color(0xFF33202E)
          : const Color(0xFFFBEAF3);
    }
    if (id.contains('home') || id.contains('منزل')) {
      return AppColors.isDark
          ? const Color(0xFF33301C)
          : const Color(0xFFF7F0DC);
    }
    return AppColors.plate;
  }

  static Color iconColorFor(Category category) {
    final String id = '${category.id} ${category.nameEn} ${category.nameAr}'
        .toLowerCase();
    if (id.contains('electronic') || id.contains('إلكترون')) {
      return AppColors.isDark
          ? const Color(0xFF4CC79A)
          : const Color(0xFF0E7A5F);
    }
    if (id.contains('cloth') ||
        id.contains('fashion') ||
        id.contains('ملابس')) {
      return AppColors.accent;
    }
    if (id.contains('entertainment') || id.contains('ترفيه')) {
      return AppColors.isDark
          ? const Color(0xFFB3A6F2)
          : const Color(0xFF6D5BD0);
    }
    if (id.contains('beauty') ||
        id.contains('health') ||
        id.contains('جمال') ||
        id.contains('صحة')) {
      return AppColors.isDark
          ? const Color(0xFFF0A6C8)
          : const Color(0xFFC2437E);
    }
    if (id.contains('home') || id.contains('منزل')) {
      return AppColors.isDark
          ? const Color(0xFFE8D28A)
          : const Color(0xFF9A7B1E);
    }
    return AppColors.muted;
  }
}
