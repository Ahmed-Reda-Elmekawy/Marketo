import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';

void main() {
  testWidgets('catalog shows demo products on first launch',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MarketoApp());
    await tester.pumpAndSettle();

    expect(find.text('ماركتو'), findsOneWidget);
    expect(find.text('سماعات بلوتوث برو'), findsOneWidget);
  });

  testWidgets('language button switches the interface to English',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MarketoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Marketo'), findsOneWidget);
    expect(find.text('Wireless Earbuds Pro'), findsOneWidget);
  });
}
