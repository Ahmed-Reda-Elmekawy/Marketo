/// Global, compile-time application constants.
abstract final class AppConstants {
  static const String appName = 'Marketo';
  static const String currencyCode = 'EGP';
  static const String defaultLocaleCode = 'ar';

  /// Base URL of the Marketo Odoo backend. Filled in when the Odoo data
  /// source is enabled; empty means the app runs on bundled demo data.
  static const String odooBaseUrl = '';
}
