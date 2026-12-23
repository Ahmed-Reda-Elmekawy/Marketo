import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';

void main() {
  testWidgets('home tab shows the catalog with demo products',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MarketoApp());
    await tester.pump(const Duration(milliseconds: 120));
    await tester.pump(const Duration(milliseconds: 120));

    expect(find.text('ماركتو'), findsOneWidget);
    expect(find.text('سماعات بلوتوث برو'), findsOneWidget);
    expect(find.text('الرئيسية'), findsOneWidget);
  });
}
