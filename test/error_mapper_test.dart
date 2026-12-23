import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:marketo/core/error/error_mapper.dart';
import 'package:marketo/core/error/exceptions.dart';
import 'package:marketo/core/error/failures.dart';
import 'package:marketo/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  const AppLocalizations english = AppLocalizations(Locale('en'));
  const AppLocalizations arabic = AppLocalizations(Locale('ar'));

  group('mapError', () {
    test('a connection failure is a network error', () {
      expect(
        mapError(http.ClientException('offline')).kind,
        AppErrorKind.network,
      );
      expect(mapError(const FormatException('bad')).kind, AppErrorKind.network);
    });

    test('server, parsing and repository failures are unavailable', () {
      expect(
        mapError(const ServerException('x', statusCode: 500)).kind,
        AppErrorKind.unavailable,
      );
      expect(
        mapError(const ParsingException('x')).kind,
        AppErrorKind.unavailable,
      );
      expect(mapError(const Failure('x')).kind, AppErrorKind.unavailable);
    });

    test('anything else is unknown', () {
      expect(mapError(Object()).kind, AppErrorKind.unknown);
    });
  });

  group('messages', () {
    test('are short shopper sentences in both languages', () {
      const AppError network = AppError(AppErrorKind.network);
      const AppError unavailable = AppError(AppErrorKind.unavailable);

      expect(network.message(english), contains('connection'));
      expect(network.message(arabic), contains('الإنترنت'));
      expect(unavailable.message(english), contains('try again'));
      expect(unavailable.message(arabic), contains('جرب'));
    });

    test('never mention a backend, a model or a status code', () {
      for (final AppErrorKind kind in AppErrorKind.values) {
        final String text = AppError(kind).message(english);
        expect(text.toLowerCase(), isNot(contains('odoo')));
        expect(text.toLowerCase(), isNot(contains('http')));
        expect(text.toLowerCase(), isNot(contains('json')));
        expect(RegExp(r'\b[45]\d\d\b').hasMatch(text), isFalse);
      }
    });
  });
}
