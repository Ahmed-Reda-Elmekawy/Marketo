/// Build-time switches.
///
/// No credentials live here: the app ships with the bundled demo catalog and
/// the Odoo source stays behind a flag until the real, secret-free read path
/// is added after the demo.
abstract final class AppConfig {
  /// Flip on only with a source that needs no credentials.
  static const bool enableOdoo = false;

  /// Base URL of the Marketo Odoo instance. Not a secret.
  static const String odooBaseUrl = '';
}
