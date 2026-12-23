import 'package:http/http.dart' as http;

import '../../l10n/app_localizations.dart';
import 'exceptions.dart';
import 'failures.dart';

/// Everything the shopper can be told when something goes wrong.
///
/// Nothing here mentions a backend, a model, a field or a status code: the UI
/// only ever shows one of these short sentences.
enum AppErrorKind {
  network,
  unavailable,
  invalidCode,
  expiredCode,
  codeAlreadyUsed,
  unknown,
}

class AppError {
  const AppError(this.kind);

  final AppErrorKind kind;

  String message(AppLocalizations l10n) {
    switch (kind) {
      case AppErrorKind.network:
        return l10n.errorNetwork;
      case AppErrorKind.unavailable:
        return l10n.errorUnavailable;
      case AppErrorKind.invalidCode:
        return l10n.couponInvalid;
      case AppErrorKind.expiredCode:
        return l10n.couponExpired;
      case AppErrorKind.codeAlreadyUsed:
        return l10n.couponAlreadyUsed;
      case AppErrorKind.unknown:
        return l10n.errorUnknown;
    }
  }
}

/// Turns any thrown object into one shopper-facing error.
AppError mapError(Object error) {
  if (error is http.ClientException || error is FormatException) {
    return const AppError(AppErrorKind.network);
  }
  if (error is ServerException ||
      error is ParsingException ||
      error is Failure) {
    return const AppError(AppErrorKind.unavailable);
  }
  return const AppError(AppErrorKind.unknown);
}
