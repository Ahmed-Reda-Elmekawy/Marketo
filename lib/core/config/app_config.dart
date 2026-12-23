/// Build-time configuration.
///
/// Nothing secret is committed: the values are passed at build time, for
/// example
/// `flutter run --dart-define=ODOO_BASE_URL=https://marketo.odoo.com ...`.
/// With no values the app runs on the bundled demo catalog.
abstract final class AppConfig {
  static const String odooBaseUrl =
      String.fromEnvironment('ODOO_BASE_URL', defaultValue: '');
  static const String odooDatabase =
      String.fromEnvironment('ODOO_DB', defaultValue: '');
  static const String odooLogin =
      String.fromEnvironment('ODOO_LOGIN', defaultValue: '');
  static const String odooPassword =
      String.fromEnvironment('ODOO_PASSWORD', defaultValue: '');

  /// True when an Odoo backend is configured for this build.
  static bool get hasOdoo =>
      odooBaseUrl.isNotEmpty &&
      odooDatabase.isNotEmpty &&
      odooLogin.isNotEmpty &&
      odooPassword.isNotEmpty;
}
