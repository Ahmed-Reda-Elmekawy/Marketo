import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_shell.dart';
import '../../features/account/domain/entities/address.dart';
import '../../features/account/domain/entities/order_record.dart';
import '../../features/account/presentation/pages/account_page.dart';
import '../../features/account/presentation/pages/addresses_page.dart';
import '../../features/account/presentation/pages/help_page.dart';
import '../../features/account/presentation/pages/my_orders_page.dart';
import '../../features/account/presentation/pages/new_address_page.dart';
import '../../features/account/presentation/pages/notifications_page.dart';
import '../../features/account/presentation/pages/order_tracking_page.dart';
import '../../features/account/presentation/pages/pick_on_map_page.dart';
import '../../features/account/presentation/pages/settings_page.dart';
import '../../features/auth/presentation/pages/code_sent_page.dart';
import '../../features/auth/presentation/pages/confirm_password_page.dart';
import '../../features/auth/presentation/pages/create_account_page.dart';
import '../../features/auth/presentation/pages/forgot_password_page.dart';
import '../../features/auth/presentation/pages/new_password_page.dart';
import '../../features/auth/presentation/pages/password_changed_page.dart';
import '../../features/auth/presentation/pages/reset_otp_page.dart';
import '../../features/auth/presentation/pages/sign_in_page.dart';
import '../../features/auth/presentation/pages/verification_code_page.dart';
import '../../features/auth/presentation/pages/verify_email_page.dart';
import '../../features/auth/presentation/pages/verify_phone_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/catalog/presentation/pages/categories_page.dart';
import '../../features/catalog/presentation/pages/filters_page.dart';
import '../../features/catalog/presentation/pages/search_page.dart';
import '../../features/checkout/presentation/pages/checkout_page.dart';
import '../../features/checkout/presentation/pages/success_page.dart';
import '../../features/favourites/presentation/pages/favourites_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/product/presentation/pages/product_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';

/// Application router. A single instance is created at startup.
abstract final class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: <RouteBase>[
      GoRoute(
        path: AppRoutes.splash,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashPage(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        builder: (BuildContext context, GoRouterState state) =>
            const OnboardingPage(),
      ),
      ShellRoute(
        builder: (
          BuildContext context,
          GoRouterState state,
          Widget child,
        ) =>
            AppShell(location: state.uri.path, child: child),
        routes: <RouteBase>[
          GoRoute(
            path: AppRoutes.catalog,
            builder: (BuildContext context, GoRouterState state) =>
                const CatalogPage(),
          ),
          GoRoute(
            path: AppRoutes.categories,
            builder: (BuildContext context, GoRouterState state) =>
                const CategoriesPage(),
          ),
          GoRoute(
            path: AppRoutes.favourites,
            builder: (BuildContext context, GoRouterState state) =>
                const FavouritesPage(),
          ),
          GoRoute(
            path: AppRoutes.cart,
            builder: (BuildContext context, GoRouterState state) =>
                const CartPage(),
          ),
          GoRoute(
            path: AppRoutes.account,
            builder: (BuildContext context, GoRouterState state) =>
                const AccountPage(),
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.signIn,
        builder: (BuildContext context, GoRouterState state) =>
            const SignInPage(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        builder: (BuildContext context, GoRouterState state) =>
            const CreateAccountPage(),
      ),
      GoRoute(
        path: AppRoutes.verificationCode,
        builder: (BuildContext context, GoRouterState state) {
          final String target = state.extra is String
              ? state.extra! as String
              : (state.extra is Map<String, String>
                  ? ((state.extra! as Map<String, String>)['target'] ?? '')
                  : (state.uri.queryParameters['target'] ?? ''));
          return VerificationCodePage(target: target);
        },
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          if (extra is Map<String, String>) {
            return VerifyEmailPage(
              target: extra['target'] ?? '',
              phone: extra['phone'] ?? '',
            );
          }
          return VerifyEmailPage(
            target: extra is String ? extra : '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.verifyPhone,
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          final String target = extra is Map<String, String>
              ? (extra['target'] ?? '')
              : (extra is String ? extra : '');
          return VerifyPhonePage(target: target);
        },
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (BuildContext context, GoRouterState state) =>
            const ForgotPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.resetOtp,
        builder: (BuildContext context, GoRouterState state) => ResetOtpPage(
          target: state.extra is String
              ? state.extra! as String
              : (state.uri.queryParameters['target'] ?? ''),
        ),
      ),
      GoRoute(
        path: AppRoutes.codeSent,
        builder: (BuildContext context, GoRouterState state) =>
            CodeSentPage(target: state.extra is String ? state.extra! as String : ''),
      ),
      GoRoute(
        path: AppRoutes.confirmPassword,
        builder: (BuildContext context, GoRouterState state) =>
            const ConfirmPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.newPassword,
        builder: (BuildContext context, GoRouterState state) =>
            const NewPasswordPage(),
      ),
      GoRoute(
        path: AppRoutes.passwordChanged,
        builder: (BuildContext context, GoRouterState state) =>
            const PasswordChangedPage(),
      ),
      GoRoute(
        path: '${AppRoutes.product}/:id',
        builder: (BuildContext context, GoRouterState state) =>
            ProductPage(productId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.filters,
        builder: (BuildContext context, GoRouterState state) =>
            const FiltersPage(),
      ),
      GoRoute(
        path: AppRoutes.search,
        builder: (BuildContext context, GoRouterState state) =>
            const SearchPage(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (BuildContext context, GoRouterState state) =>
            const CheckoutPage(),
      ),
      GoRoute(
        path: AppRoutes.success,
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          return SuccessPage(
            order: extra is OrderRecord ? extra : null,
            orderNumber: extra is String ? extra : '',
          );
        },
      ),
      GoRoute(
        path: AppRoutes.newAddress,
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          return NewAddressPage(
            address: extra is Address ? extra : null,
          );
        },
        routes: <RouteBase>[
          GoRoute(
            path: 'edit',
            builder: (BuildContext context, GoRouterState state) {
              final Object? extra = state.extra;
              return NewAddressPage(
                address: extra is Address ? extra : null,
              );
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.pickOnMap,
        builder: (BuildContext context, GoRouterState state) =>
            const PickOnMapPage(),
      ),
      GoRoute(
        path: AppRoutes.myOrders,
        builder: (BuildContext context, GoRouterState state) =>
            const MyOrdersPage(),
      ),
      GoRoute(
        path: '${AppRoutes.orderTracking}/:id',
        builder: (BuildContext context, GoRouterState state) =>
            OrderTrackingPage(orderId: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (BuildContext context, GoRouterState state) =>
            const NotificationsPage(),
      ),
      GoRoute(
        path: AppRoutes.help,
        builder: (BuildContext context, GoRouterState state) =>
            const HelpPage(),
      ),
      GoRoute(
        path: AppRoutes.settings,
        builder: (BuildContext context, GoRouterState state) =>
            const SettingsPage(),
      ),
      GoRoute(
        path: AppRoutes.addresses,
        builder: (BuildContext context, GoRouterState state) =>
            const AddressesPage(),
        routes: <RouteBase>[
          GoRoute(
            path: 'select',
            builder: (BuildContext context, GoRouterState state) =>
                const AddressesPage(selectMode: true),
          ),
        ],
      ),
    ],
  );
}
