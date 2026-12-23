/// Route paths of the app, kept in one place so navigation stays typo-free.
abstract final class AppRoutes {
  static const String catalog = '/';
  static const String product = '/product';
  static const String cart = '/cart';
  static const String checkout = '/checkout';

  static String productPath(String id) => '$product/$id';
}
