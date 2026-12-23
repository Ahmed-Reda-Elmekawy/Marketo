import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';

void main() {
  testWidgets('catalog renders the demo products on first launch',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MarketoApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('ماركتو'), findsOneWidget);
    expect(find.text('سماعات بلوتوث برو'), findsOneWidget);
  });
}
