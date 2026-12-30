import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/core/theme/design_tokens.dart';
import 'package:marketo/core/theme/theme_cubit.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('Arabic Night is the base mode and palette switches to Daylight', () {
    expect(ThemeCubit(initial: ThemeMode.dark).state, ThemeMode.dark);
    AppColors.applyBrightness(Brightness.dark);
    expect(AppColors.background, const Color(0xFF0B1426));
    expect(AppColors.primary, const Color(0xFFFFB44A));
    expect(AppColors.ink, const Color(0xFFF5F7FA));
    AppColors.applyBrightness(Brightness.light);
    expect(AppColors.background, const Color(0xFFF8F5EF));
    expect(AppColors.primary, const Color(0xFFF6A528));
    expect(AppColors.ink, const Color(0xFF111827));
    AppColors.applyBrightness(Brightness.dark);
  });

  test('design tokens expose the shared scales and brand assets', () {
    expect(SpacingTokens.s4, 4);
    expect(SpacingTokens.s64, 64);
    expect(RadiusTokens.r24, 24);
    expect(RadiusTokens.pill, 999);
    expect(BrandAssets.wordmarkFor(Brightness.dark), BrandAssets.wordmarkNight);
    expect(
      BrandAssets.wordmarkFor(Brightness.light),
      BrandAssets.wordmarkDaylight,
    );
    expect(MotionTokens.splashDotFade.inMilliseconds, 220);
    expect(MotionTokens.splashLoadingDelay.inMilliseconds, 700);
    expect(MotionTokens.splashBrandHold.inMilliseconds, 2200);
  });
}
