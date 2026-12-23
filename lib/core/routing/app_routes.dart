/// Route paths of the app, kept in one place so navigation stays typo-free.
abstract final class AppRoutes {
  static const String catalog = '/';
  static const String categories = '/categories';
  static const String cart = '/cart';
  static const String account = '/account';
  static const String product = '/product';
  static const String checkout = '/checkout';
  static const String success = '/success';

  static String productPath(String id) => '$product/$id';
}
