import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/widgets/bidi_text.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('bidiTextDirection', () {
    test('Arabic catalogue names are RTL even in English mode', () {
      expect(bidiTextDirection('سماعات بلوتوث مغناطيسية'), TextDirection.rtl);
      expect(bidiTextDirection('إيربودز M5'), TextDirection.rtl);
      expect(bidiTextDirection('طقم 6 في 1'), TextDirection.rtl);
    });

    test('Latin catalogue names are LTR even in Arabic mode', () {
      expect(bidiTextDirection('FK88 Smart Watch'), TextDirection.ltr);
      expect(bidiTextDirection('Samsung F9 Pro Plus'), TextDirection.ltr);
    });

    test('leading numbers and punctuation do not decide direction', () {
      expect(bidiTextDirection('360° حامل موبايل'), TextDirection.rtl);
      expect(bidiTextDirection('2-in-1 syringe'), TextDirection.ltr);
      expect(bidiTextDirection('360'), isNull);
      expect(bidiTextDirection(''), isNull);
    });
  });

  testWidgets('Arabic name aligns right inside an LTR interface', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.ltr,
          child: Scaffold(
            body: SizedBox(
              width: 300,
              child: BidiText('سماعات بلوتوث', expand: true),
            ),
          ),
        ),
      ),
    );
    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.textDirection, TextDirection.rtl);
    // Right aligned: the glyphs end at the right edge of the 300 box.
    final Rect rect = tester.getRect(find.byType(Text));
    expect(rect.right, 300);
    final RenderBox box = tester.renderObject<RenderBox>(find.byType(Text));
    expect(box.size.width, 300);
  });

  testWidgets('English name keeps LTR direction inside an RTL interface', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: BidiText('FK88 Smart Watch', expand: true)),
        ),
      ),
    );
    final Text text = tester.widget<Text>(find.byType(Text));
    expect(text.textDirection, TextDirection.ltr);
  });
}
