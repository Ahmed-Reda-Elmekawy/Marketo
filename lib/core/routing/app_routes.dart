/// Route paths of the app, kept in one place so navigation stays typo-free.
abstract final class AppRoutes {
  // Tabs
  static const String catalog = '/';
  static const String categories = '/categories';
  static const String cart = '/cart';
  static const String account = '/account';

  // Entry and auth
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String signIn = '/sign-in';
  static const String createAccount = '/create-account';
  static const String verificationCode = '/verification-code';
  static const String verifyEmail = '/verify-email';
  static const String verifyPhone = '/verify-phone';
  static const String forgotPassword = '/forgot-password';
  static const String resetOtp = '/reset-otp';
  static const String codeSent = '/code-sent';
  static const String confirmPassword = '/confirm-password';
  static const String newPassword = '/new-password';
  static const String passwordChanged = '/password-changed';

  // Shop
  static const String product = '/product';
  static const String filters = '/filters';
  static const String search = '/search';
  static const String favourites = '/favourites';
  static const String checkout = '/checkout';
  static const String success = '/success';

  // Account and support
  static const String newAddress = '/new-address';
  static const String editAddress = '/new-address/edit';
  static const String pickOnMap = '/pick-on-map';
  static const String myOrders = '/orders';
  static const String orderTracking = '/order-tracking';
  static const String notifications = '/notifications';
  static const String help = '/help';
  static const String settings = '/settings';
  static const String addresses = '/addresses';
  static const String addressesSelect = '/addresses/select';

  static String productPath(String id) => '$product/$id';
  static String orderTrackingPath(String id) => '$orderTracking/$id';
}
