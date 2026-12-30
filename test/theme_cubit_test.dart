import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('dark is the base mode and palette switches to warm cream light', () {
    expect(ThemeCubit(initial: ThemeMode.dark).state, ThemeMode.dark);
    AppColors.applyBrightness(Brightness.dark);
    expect(AppColors.background, const Color(0xFF14302A));
    expect(AppColors.ink, const Color(0xFFF2F5F0));
    AppColors.applyBrightness(Brightness.light);
    expect(AppColors.background, const Color(0xFFFAF7F2));
    expect(AppColors.ink, const Color(0xFF14201B));
    expect(AppColors.primary, const Color(0xFF0B3D2E));
    AppColors.applyBrightness(Brightness.dark);
  });
}
