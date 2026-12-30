import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/theme/app_colors.dart';
import 'package:marketo/features/splash/presentation/pages/splash_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('splash is logo-only with no welcome or footer text', (
    WidgetTester tester,
  ) async {
    AppColors.applyBrightness(Brightness.dark);
    await tester.pumpWidget(
      const MaterialApp(locale: Locale('ar'), home: SplashPage()),
    );
    await tester.pump();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(find.byType(Text), findsNothing);
    expect(find.bySemanticsLabel('Marketo'), findsOneWidget);

    // Dispose before the brand hold ends so no timers leak out.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
