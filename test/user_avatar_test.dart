import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:marketo/core/widgets/user_avatar.dart';
import 'package:material_ui/material_ui.dart';

Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: Center(child: child)));
}

void main() {
  group('UserAvatar', () {
    testWidgets('no uploaded photo shows the default person icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const UserAvatar()));
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('a missing photo file falls back to the default icon',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(const UserAvatar(avatarPath: '/no/such/avatar.jpg')),
      );
      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
      expect(find.byType(Image), findsNothing);
    });

    testWidgets('an unreadable photo file falls back to the default icon',
        (WidgetTester tester) async {
      // Sync IO: awaiting real file IO inside testWidgets' fake-async
      // zone never completes.
      final Directory dir =
          Directory.systemTemp.createTempSync('marketo_avatar_test');
      addTearDown(() => dir.delete(recursive: true));
      final File corrupt = File('${dir.path}/avatar.jpg');
      corrupt.writeAsStringSync('not an image');

      // Image decoding is real async work, so mount and let it fail
      // inside runAsync, then rebuild so the error fallback shows.
      await tester.runAsync(() async {
        await tester.pumpWidget(_host(UserAvatar(avatarPath: corrupt.path)));
        await Future<void>.delayed(const Duration(milliseconds: 500));
      });
      await tester.pump();

      expect(find.byIcon(Icons.person_rounded), findsOneWidget);
    });

    testWidgets('camera badge only shows when editable',
        (WidgetTester tester) async {
      await tester.pumpWidget(_host(const UserAvatar()));
      expect(find.byIcon(Icons.camera_alt_rounded), findsNothing);

      await tester.pumpWidget(
        _host(const UserAvatar(showCameraBadge: true)),
      );
      expect(find.byIcon(Icons.camera_alt_rounded), findsOneWidget);
    });
  });
}
