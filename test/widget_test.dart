import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/app/app.dart';

void main() {
  testWidgets('app starts and shows the app name', (WidgetTester tester) async {
    await tester.pumpWidget(const MarketoApp());
    expect(find.text('Marketo'), findsOneWidget);
  });
}
