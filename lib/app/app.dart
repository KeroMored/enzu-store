import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/services/firebase_service.dart';
import '../core/services/auth_service.dart';
import '../core/services/storage_service.dart';
import '../core/services/cart_service.dart';
import '../core/services/device_service.dart';
import '../data/repositories/user_repository.dart';
import '../data/repositories/product_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/admin_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/cart_repository.dart';
import '../data/repositories/coupon_repository.dart';
import '../data/repositories/game_repository.dart';
import '../data/repositories/loyalty_points_repository.dart';
import '../features/catalog/presentation/cubits/catalog_cubit.dart';
import '../features/cart/presentation/cubits/cart_cubit.dart';
import '../features/product_details/presentation/cubits/product_details_cubit.dart';
import '../features/checkout/presentation/cubits/checkout_cubit.dart';
import '../features/admin/presentation/cubits/admin_auth_cubit.dart';
import 'router/app_router.dart';
import 'router/route_guards.dart';
import 'theme/app_theme.dart';

class EcommerceApp extends StatefulWidget {
  final FirebaseService firebaseService;

  const EcommerceApp({super.key, required this.firebaseService});

  @override
  State<EcommerceApp> createState() => _EcommerceAppState();
}

class _EcommerceAppState extends State<EcommerceApp> {
  late Future<SharedPreferences> _prefsFuture;

  @override
  void initState() {
    super.initState();
    _prefsFuture = SharedPreferences.getInstance();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: _prefsFuture,
      builder: (context, snapshot) {
        // Don't show any splash here - index.html splash will handle it
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final prefs = snapshot.data!;

        // Initialize services
        final authService = AuthService(widget.firebaseService);
        final storageService = StorageService(widget.firebaseService);

        // Initialize repositories
        final userRepository = UserRepository(widget.firebaseService);
        final productRepository = ProductRepository(widget.firebaseService);
        final categoryRepository = CategoryRepository(widget.firebaseService);
        final adminRepository = AdminRepository(widget.firebaseService);
        final cartRepository = CartRepository(prefs);
        final settingsRepository = SettingsRepository(widget.firebaseService);
        
        // Game & Rewards repositories (order matters - LoyaltyPointsRepository first)
        final deviceService = DeviceService();
        final couponRepository = CouponRepository(
          firestore: widget.firebaseService.firestore,
          deviceService: deviceService,
        );
        final loyaltyPointsRepository = LoyaltyPointsRepository(
          firestore: widget.firebaseService.firestore,
          deviceService: deviceService,
          couponRepository: couponRepository,
        );
        final gameRepository = GameRepository(
          firestore: widget.firebaseService.firestore,
          deviceService: deviceService,
          couponRepository: couponRepository,
        );
        
        // OrderRepository with loyalty points integration
        final orderRepository = OrderRepository(
          widget.firebaseService,
          loyaltyPointsRepository: loyaltyPointsRepository,
          couponRepository: couponRepository, // ✨ إضافة CouponRepository
        );

        // Initialize cart service
        final cartService = CartService(widget.firebaseService);

        // Initialize router with guards
        final routeGuards = RouteGuards(
          authService: authService,
          userRepository: userRepository,
        );
        final appRouter = AppRouter(routeGuards);

        return MultiRepositoryProvider(
          providers: [
            RepositoryProvider.value(value: widget.firebaseService),
            RepositoryProvider.value(value: authService),
            RepositoryProvider.value(value: storageService),
            RepositoryProvider.value(value: cartService),
            RepositoryProvider.value(value: userRepository),
            RepositoryProvider.value(value: productRepository),
            RepositoryProvider.value(value: categoryRepository),
            RepositoryProvider.value(value: orderRepository),
            RepositoryProvider.value(value: adminRepository),
            RepositoryProvider.value(value: settingsRepository),
            ChangeNotifierProvider.value(value: cartRepository),
            // Game & Rewards
            RepositoryProvider.value(value: deviceService),
            RepositoryProvider.value(value: couponRepository),
            RepositoryProvider.value(value: gameRepository),
            RepositoryProvider.value(value: loyaltyPointsRepository),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider(create: (context) => CatalogCubit(productRepository)),
              BlocProvider(create: (context) => CartCubit(cartService)),
              BlocProvider(
                create: (context) =>
                    ProductDetailsCubit(productRepository, cartService),
              ),
              BlocProvider(
                create: (context) =>
                    CheckoutCubit(orderRepository, productRepository),
              ),
              BlocProvider(
                create: (context) => AdminAuthCubit(authService, adminRepository),
              ),
            ],
            child: MaterialApp.router(
              title: 'ENZU STORE',
              debugShowCheckedModeBanner: false,

              // Theme
              theme: AppTheme.lightTheme(),

              // Localization
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('ar', ''), Locale('en', '')],
              locale: const Locale('ar', ''),

              // Router
              routerConfig: appRouter.router,
            ),
          ),
        );
      },
    );
  }
}
