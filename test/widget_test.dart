import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';

void main() {
  testWidgets('app starts in Arabic', (WidgetTester tester) async {
    await tester.pumpWidget(const MarketoApp());
    await tester.pumpAndSettle();
    expect(find.text('ماركتو'), findsOneWidget);
  });
}
