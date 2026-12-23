import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/theme/marketo_theme.dart';
import 'package:marketo/core/theme/tokens/color_tokens.dart';
import 'package:marketo/core/theme/tokens/radius_tokens.dart';
import 'package:marketo/core/theme/tokens/shadow_tokens.dart';
import 'package:marketo/core/theme/tokens/spacing_tokens.dart';
import 'package:marketo/core/theme/tokens/typography_tokens.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('colour roles', () {
    test('match the brand table', () {
      const MarketoColorTokens c = MarketoColorTokens.light;

      expect(c.ink, const Color(0xFF0F172A));
      expect(c.accent, const Color(0xFFFF6B35));
      expect(c.background, const Color(0xFFF8FAFC));
      expect(c.border, const Color(0xFFE2E8F0));
      expect(c.mutedText, const Color(0xFF64748B));
      expect(c.success, const Color(0xFF16A34A));
      expect(c.successTint, const Color(0xFFECFDF5));
      expect(c.error, const Color(0xFFDC2626));
      expect(c.errorTint, const Color(0xFFFEF2F2));
    });
  });

  group('spacing scale', () {
    test('is 4, 8, 12, 16, 20, 24, 32, 40, 48 with a 16 safe padding', () {
      expect(
        <double>[
          MarketoSpacing.x1,
          MarketoSpacing.x2,
          MarketoSpacing.x3,
          MarketoSpacing.x4,
          MarketoSpacing.x5,
          MarketoSpacing.x6,
          MarketoSpacing.x7,
          MarketoSpacing.x8,
          MarketoSpacing.x9,
        ],
        <double>[4, 8, 12, 16, 20, 24, 32, 40, 48],
      );
      expect(MarketoSpacing.safe, 16);
    });
  });

  group('radii', () {
    test('follow the delta: card 16, button 12, input 12, chip 999, sheet 24',
        () {
      expect(MarketoRadius.card, 16);
      expect(MarketoRadius.button, 12);
      expect(MarketoRadius.field, 12);
      expect(MarketoRadius.chip, 999);
      expect(MarketoRadius.sheet, 24);
    });
  });

  group('shadows', () {
    test('carry the spec offsets, blurs and colours', () {
      expect(MarketoShadow.card.single.offset, const Offset(0, 2));
      expect(MarketoShadow.card.single.blurRadius, 8);
      expect(MarketoShadow.card.single.color, const Color(0x0F0F172A));
      expect(MarketoShadow.raised.single.offset, const Offset(0, 8));
      expect(MarketoShadow.raised.single.blurRadius, 24);
      expect(MarketoShadow.raised.single.color, const Color(0x240F172A));
    });
  });

  group('Cairo text scale', () {
    test('matches the six styles in the spec', () {
      expect(MarketoTypography.h1.fontSize, 30);
      expect(MarketoTypography.h1.fontWeight, FontWeight.w900);
      expect(MarketoTypography.h2.fontSize, 22);
      expect(MarketoTypography.h2.fontWeight, FontWeight.w800);
      expect(MarketoTypography.h3.fontSize, 18);
      expect(MarketoTypography.h3.fontWeight, FontWeight.w700);
      expect(MarketoTypography.body.fontSize, 15);
      expect(MarketoTypography.body.fontWeight, FontWeight.w500);
      expect(MarketoTypography.small.fontSize, 13);
      expect(MarketoTypography.small.fontWeight, FontWeight.w600);
      expect(MarketoTypography.caption.fontSize, 11);
      expect(MarketoTypography.caption.fontWeight, FontWeight.w600);
      expect(MarketoTypography.fontFamily, 'Cairo');
    });
  });

  group('light theme', () {
    test('builds from the tokens', () {
      final ThemeData theme = MarketoTheme.light();

      expect(theme.scaffoldBackgroundColor, MarketoColorTokens.light.background);
      expect(theme.colorScheme.primary, MarketoColorTokens.light.ink);
      expect(theme.colorScheme.secondary, MarketoColorTokens.light.accent);
      expect(theme.textTheme.headlineLarge?.fontSize, 30);
      expect(theme.textTheme.bodyMedium?.fontSize, 15);
      expect(theme.cardTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.dividerTheme.color, MarketoColorTokens.light.border);
    });

    test('builds from any colour set, so a dark palette is values only', () {
      final ThemeData theme = MarketoTheme.build(
        MarketoColorTokens.light,
        Brightness.dark,
      );

      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.textTheme.headlineLarge?.fontSize, 30);
    });
  });
}
