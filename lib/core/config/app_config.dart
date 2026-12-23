/// Build-time configuration.
///
/// The app holds no credentials: it only knows the URL of the Marketo API
/// worker, which keeps the Odoo key server side.
///
/// ```bash
/// flutter run -d chrome --dart-define=API_BASE_URL=https://marketo-api.example.workers.dev
/// ```
///
/// With no value the app runs on the bundled demo catalog.
abstract final class AppConfig {
  static const String apiBaseUrl =
      String.fromEnvironment('API_BASE_URL', defaultValue: '');

  /// True when the worker URL was provided for this build.
  static bool get hasApi => apiBaseUrl.isNotEmpty;
}
