/// Transport-agnostic HTTP contract used by remote data sources.
///
/// The concrete client is added with the Odoo data source; nothing in the
/// app depends on the transport itself.
abstract interface class ApiClient {
  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
  });

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
  });
}
