import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/home/presentation/pages/new_home_page.dart';
import '../../features/catalog/presentation/pages/catalog_page.dart';
import '../../features/product_details/presentation/pages/new_product_details_page.dart';
import '../../features/cart/presentation/pages/cart_page.dart';
import '../../features/checkout/presentation/pages/new_checkout_page.dart';
import '../../features/orders/presentation/pages/orders_page.dart';
import '../../features/orders/presentation/pages/order_confirmation_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/bundles/presentation/pages/bundles_page.dart';
import '../../features/loyalty/presentation/pages/loyalty_points_page.dart';
import '../../features/game/presentation/pages/games_hub_page.dart';
import '../../features/game/presentation/pages/xo_instructions_page.dart';
import '../../features/game/presentation/pages/spinner_game_page.dart';
import '../../features/game/presentation/pages/scratch_game_page.dart';
import '../../features/admin/presentation/pages/admin_login_page.dart';
import '../../features/admin/presentation/pages/signup_page.dart';
import '../../features/admin/presentation/pages/new_admin_dashboard_page.dart';
import '../../features/admin/presentation/pages/admin_products_page.dart';
import '../../features/admin/presentation/pages/admin_debug_page.dart';
import '../../features/admin/presentation/pages/new_inventory_page.dart';
import '../../features/admin/presentation/pages/admin_orders_page.dart';
import '../../features/admin/presentation/pages/admin_analytics_page.dart';
import '../../features/admin/presentation/pages/admin_suppliers_page.dart';
import '../../features/admin/presentation/pages/admin_reports_page.dart';
import '../../features/admin/presentation/pages/admin_settings_page.dart';
import '../../features/admin/presentation/pages/admin_shipping_settings_page.dart';
import '../../features/inventory/presentation/pages/inventory_page.dart';
import '../../features/accounting/presentation/pages/accounting_page.dart';
import '../../core/animations/motion_constants.dart';
import 'route_guards.dart';

class AppRouter {
  final RouteGuards routeGuards;

  AppRouter(this.routeGuards);

  /// Creates a smooth fade transition for page changes
  CustomTransitionPage<T> _fadeTransitionPage<T>({
    required Widget child,
    required GoRouterState state,
    String? name,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      name: name,
      child: child,
      transitionDuration: MotionConstants.durationStandard,
      reverseTransitionDuration: MotionConstants.durationFast,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(
            curve: MotionConstants.curveEaseOutCubic,
          ).animate(animation),
          child: child,
        );
      },
    );
  }

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    debugLogDiagnostics: false,
    // NO redirect - causes type errors on web
    routes: [
      // Public routes
      GoRoute(
        path: '/',
        name: 'home',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const NewHomePage(),
          state: state,
          name: 'home',
        ),
      ),
      GoRoute(
        path: '/catalog',
        name: 'catalog',
        pageBuilder: (context, state) {
          final category = state.uri.queryParameters['category'];
          return _fadeTransitionPage(
            child: CatalogPage(categoryId: category),
            state: state,
            name: 'catalog',
          );
        },
      ),
      GoRoute(
        path: '/product/:id',
        name: 'product_details',
        pageBuilder: (context, state) {
          final productId = state.pathParameters['id']!;
          return _fadeTransitionPage(
            child: NewProductDetailsPage(productId: productId),
            state: state,
            name: 'product_details',
          );
        },
      ),
      GoRoute(
        path: '/cart',
        name: 'cart',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const CartPage(),
          state: state,
          name: 'cart',
        ),
      ),
      GoRoute(
        path: '/checkout',
        name: 'checkout',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const NewCheckoutPage(),
          state: state,
          name: 'checkout',
        ),
      ),
      GoRoute(
        path: '/order-confirmation/:orderId',
        name: 'order_confirmation',
        pageBuilder: (context, state) {
          final orderId = state.pathParameters['orderId']!;
          return _fadeTransitionPage(
            child: OrderConfirmationPage(orderId: orderId),
            state: state,
            name: 'order_confirmation',
          );
        },
      ),
      GoRoute(
        path: '/orders',
        name: 'orders',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const OrdersPage(),
          state: state,
          name: 'orders',
        ),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const ProfilePage(),
          state: state,
          name: 'profile',
        ),
      ),
      GoRoute(
        path: '/bundles',
        name: 'bundles',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const BundlesPage(),
          state: state,
          name: 'bundles',
        ),
      ),
      GoRoute(
        path: '/loyalty',
        name: 'loyalty',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const LoyaltyPointsPage(),
          state: state,
          name: 'loyalty',
        ),
      ),
      GoRoute(
        path: '/games',
        name: 'games',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const GamesHubPage(),
          state: state,
          name: 'games',
        ),
      ),
      GoRoute(
        path: '/game/xo',
        name: 'game_xo',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const XOInstructionsPage(),
          state: state,
          name: 'game_xo',
        ),
      ),
      GoRoute(
        path: '/game/spinner',
        name: 'game_spinner',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const SpinnerGamePage(),
          state: state,
          name: 'game_spinner',
        ),
      ),
      GoRoute(
        path: '/game/scratch',
        name: 'game_scratch',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const ScratchGamePage(),
          state: state,
          name: 'game_scratch',
        ),
      ),

      // Admin routes
      GoRoute(
        path: '/admin/login',
        name: 'admin_login',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminLoginPage(),
          state: state,
          name: 'admin_login',
        ),
      ),
      GoRoute(
        path: '/signup',
        name: 'signup',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const SignUpPage(),
          state: state,
          name: 'signup',
        ),
      ),
      GoRoute(
        path: '/admin',
        name: 'admin_dashboard',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const NewAdminDashboardPage(),
          state: state,
          name: 'admin_dashboard',
        ),
      ),
      GoRoute(
        path: '/admin/products',
        name: 'admin_products',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminProductsPage(),
          state: state,
          name: 'admin_products',
        ),
      ),
      GoRoute(
        path: '/admin/debug',
        name: 'admin_debug',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminDebugPage(),
          state: state,
          name: 'admin_debug',
        ),
      ),
      GoRoute(
        path: '/admin/orders',
        name: 'admin_orders',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminOrdersPage(),
          state: state,
          name: 'admin_orders',
        ),
      ),
      GoRoute(
        path: '/admin/analytics',
        name: 'admin_analytics',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminAnalyticsPage(),
          state: state,
          name: 'admin_analytics',
        ),
      ),
      GoRoute(
        path: '/admin/inventory',
        name: 'admin_inventory',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const NewInventoryPage(),
          state: state,
          name: 'admin_inventory',
        ),
      ),
      GoRoute(
        path: '/admin/accounting',
        name: 'admin_accounting',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AccountingPage(),
          state: state,
          name: 'admin_accounting',
        ),
      ),
      GoRoute(
        path: '/admin/suppliers',
        name: 'admin_suppliers',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminSuppliersPage(),
          state: state,
          name: 'admin_suppliers',
        ),
      ),
      GoRoute(
        path: '/admin/reports',
        name: 'admin_reports',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminReportsPage(),
          state: state,
          name: 'admin_reports',
        ),
      ),
      GoRoute(
        path: '/admin/settings',
        name: 'admin_settings',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminSettingsPage(),
          state: state,
          name: 'admin_settings',
        ),
      ),
      GoRoute(
        path: '/admin/shipping',
        name: 'admin_shipping',
        pageBuilder: (context, state) => _fadeTransitionPage(
          child: const AdminShippingSettingsPage(),
          state: state,
          name: 'admin_shipping',
        ),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('خطأ')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'الصفحة غير موجودة',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(state.error.toString()),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('العودة للرئيسية'),
            ),
          ],
        ),
      ),
    ),
  );
}
