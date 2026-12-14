import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html show window;
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/widgets/floating_whatsapp_button.dart';
import '../../../../core/widgets/floating_cart_button.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../core/services/auth_service.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/repositories/cart_repository.dart';
import '../../../../data/repositories/game_repository.dart';
import '../../../../data/repositories/loyalty_points_repository.dart';
import '../../../admin/presentation/cubits/admin_auth_cubit.dart';
import '../../../admin/presentation/cubits/admin_auth_state.dart';
import '../../../game/presentation/widgets/game_card.dart';

class NewHomePage extends StatefulWidget {
  const NewHomePage({super.key});

  @override
  State<NewHomePage> createState() => _NewHomePageState();
}

class _NewHomePageState extends State<NewHomePage> {
  String _selectedCategory = 'all';
  final GlobalKey _productsKey = GlobalKey();
  bool _isSearching = false;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  // Pagination
  final ScrollController _scrollController = ScrollController();
  final List<ProductModel> _products = [];
  bool _isLoadingMore = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;
  static const int _pageSize = 12;
  bool _initialLoad = true;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadMore();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.7) {
      if (!_isLoadingMore && _hasMore && _searchQuery.isEmpty) {
        _loadMore();
      }
    }
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore) return;
    
    setState(() => _isLoadingMore = true);

    try {
      Query<Map<String, dynamic>> query = FirebaseFirestore.instance
          .collection('products')
          .where('isActive', isEqualTo: true)
          .where('stock', isGreaterThan: 0);
      
      // Apply category filter
      if (_selectedCategory == 'offers') {
        // عرض المنتجات اللي category = "offers" أو isBundle = true
        // استخدم OR logic عن طريق جلب كل المنتجات وفلترتها
        // Note: Firestore لا يدعم OR في نفس الـquery مباشرة
        query = query.where('category', isEqualTo: 'offers');
      } else if (_selectedCategory != 'all') {
        query = query.where('category', isEqualTo: _selectedCategory);
      }
      
      query = query.orderBy('stock', descending: false)
                   .orderBy('createdAt', descending: true);

      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.limit(_pageSize).get();

      print('📦 Fetched ${snapshot.docs.length} products for category: $_selectedCategory');
      
      if (snapshot.docs.isEmpty) {
        print('⚠️ No products found!');
        setState(() {
          _hasMore = false;
          _isLoadingMore = false;
          _initialLoad = false;
        });
        return;
      }

      final newProducts = snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();

      print('✅ Loaded products:');
      for (var product in newProducts) {
        print('   - ${product.name} (isBundle: ${product.isBundle}, category: ${product.category})');
      }

      // ✨ ترتيب المنتجات حسب الكاتيجوري (العروض → ساعات → ملابس → أحزمة → شنط → محافظ)
      if (_selectedCategory == 'all') {
        _sortProductsByCategory(newProducts);
      }

      setState(() {
        _products.addAll(newProducts);
        _lastDocument = snapshot.docs.last;
        _hasMore = snapshot.docs.length == _pageSize;
        _isLoadingMore = false;
        _initialLoad = false;
      });
    } catch (e, stackTrace) {
      // طباعة الخطأ في Console بدلاً من SnackBar
      print('❌ خطأ في تحميل المنتجات: $e');
      print('📍 Stack trace: $stackTrace');
      
      setState(() {
        _isLoadingMore = false;
        _initialLoad = false;
      });
    }
  }

  // ✨ ترتيب المنتجات حسب الكاتيجوري
  void _sortProductsByCategory(List<ProductModel> products) {
    final categoryOrder = {
      'offers': 0,      // العروض
      'watches': 1,     // ساعات
      'clothes': 2,     // ملابس
      'belts': 3,       // أحزمة
      'bags': 4,        // شنط
      'wallets': 5,     // محافظ
    };

    products.sort((a, b) {
      // إذا كان المنتج bundle (عرض)، يعتبر من فئة offers
      final categoryA = a.isBundle ? 'offers' : a.category;
      final categoryB = b.isBundle ? 'offers' : b.category;
      
      final orderA = categoryOrder[categoryA] ?? 999;
      final orderB = categoryOrder[categoryB] ?? 999;
      
      if (orderA != orderB) {
        return orderA.compareTo(orderB);
      }
      
      // إذا نفس الكاتيجوري، رتب حسب التاريخ (الأحدث أولاً)
      return b.createdAt.compareTo(a.createdAt);
    });
  }

  Future<void> _resetAndLoad() async {
    setState(() {
      _products.clear();
      _lastDocument = null;
      _hasMore = true;
      _initialLoad = true;
    });
    await _loadMore();
  }

  void _scrollToProducts() {
    final context = _productsKey.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: () async {
              // Full page reload (like hot restart)
              html.window.location.reload();
            },
            color: AppColors.primaryAccent,
            backgroundColor: AppColors.surface,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                // App Bar
                _buildAppBar(context, isMobile),

                // Hero Section
                SliverToBoxAdapter(child: _buildHeroSection(context, isMobile)),

                // Categories Section
                SliverToBoxAdapter(child: _buildCategoriesSection(context, isMobile, isTablet)),

                // Game Card - HIDDEN
                // TODO: Re-enable later
                // SliverToBoxAdapter(
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(vertical: 16),
                //     child: GameCard(
                //       gameRepository: context.read<GameRepository>(),
                //     ),
                //   ),
                // ),

                // Loyalty Points Card - HIDDEN FOR NOW
                // TODO: Re-enable later
                // SliverToBoxAdapter(
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                //     child: _buildLoyaltyPointsCard(context),
                //   ),
                // ),

                // Featured Products
                SliverToBoxAdapter(child: _buildFeaturedProducts(context, isMobile, isTablet)),

                // Footer
                SliverToBoxAdapter(child: _buildFooter(context, isMobile)),
              ],
            ),
          ),

          // WhatsApp Floating Button
          const FloatingWhatsAppButton(
            phoneNumber: '+201201470682',
            message: 'مرحباً، أريد الاستفسار عن منتجاتكم',
          ),

          // Cart Floating Button
          const FloatingCartButton(),
        ],
      ),
    );
  }

  // ==================== App Bar ====================
  Widget _buildAppBar(BuildContext context, bool isMobile) {
    final authService = context.read<AuthService>();

    return SliverAppBar(
      floating: true,
      pinned: false,
      backgroundColor: AppColors.surface,
      elevation: 0,
      toolbarHeight: isMobile ? 60 : 80,
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(
            bottom: BorderSide(color: AppColors.borderLight, width: 1),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.symmetric(horizontal: isMobile ? 8 : 24),
        child: Row(
          children: [
            // Logo (hidden when searching)
            if (!_isSearching) ...[
              Image.asset(
                'assets/images/LogoFORTAB.png',
                height: isMobile ? 45 : 55,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: isMobile ? 45 : 55,
                    height: isMobile ? 45 : 55,
                    decoration: BoxDecoration(
                      color: AppColors.primaryAccent,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.store, color: Colors.white),
                  );
                },
              ),
            ],
            
            // Search TextField (shown when searching)
            if (_isSearching) ...[
              Expanded(
                child: TextField(
                  controller: _searchController,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'ابحث عن منتج...',
                    hintStyle: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  style: AppTextStyles.bodyMedium,
                  onSubmitted: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                    _scrollToProducts();
                  },
                  onChanged: (value) {
                    // Update on every change for live search
                    if (value.isEmpty) {
                      setState(() {
                        _searchQuery = '';
                      });
                    }
                  },
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        if (!isMobile) ...[
          _buildNavLink(context, 'الرئيسية', '/'),
        ],
        IconButton(
          icon: Icon(
            _isSearching ? Icons.close : Icons.search,
            color: AppColors.textPrimary,
          ),
          onPressed: () {
            setState(() {
              if (_isSearching) {
                // Cancel search
                _isSearching = false;
                _searchQuery = '';
                _searchController.clear();
              } else {
                // Start search
                _isSearching = true;
              }
            });
          },
        ),
        // Cart Icon with Badge
        _buildCartIconWithBadge(context),
        // User Avatar or Login Button
        StreamBuilder<User?>(
          stream: authService.authStateChanges,
          builder: (context, snapshot) {
            final user = snapshot.data;
            
            if (user != null) {
              // User is logged in - show avatar
              final displayName = user.displayName ?? user.email ?? user.phoneNumber ?? '';
              final initial = displayName.isNotEmpty ? displayName[0].toUpperCase() : '👤';
              
              // Check if user is admin
              final isAdmin = user.email == 'kerolesmored@gmail.com';
              
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: PopupMenuButton<String>(
                  child: CircleAvatar(
                    backgroundColor: AppColors.primaryAccent,
                    radius: 18,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  onSelected: (value) {
                    if (value == 'dashboard') {
                      context.go('/admin');
                    } else if (value == 'profile') {
                      context.go('/profile');
                    } else if (value == 'logout') {
                      authService.signOut();
                    }
                  },
                  itemBuilder: (context) => [
                    // Show dashboard option only for admin
                    if (isAdmin)
                      const PopupMenuItem(
                        value: 'dashboard',
                        child: Row(
                          children: [
                            Icon(Icons.admin_panel_settings, size: 20, color: AppColors.primaryAccent),
                            SizedBox(width: 8),
                            Text('لوحة التحكم'),
                          ],
                        ),
                      ),
                    const PopupMenuItem(
                      value: 'profile',
                      child: Row(
                        children: [
                          Icon(Icons.person, size: 20),
                          SizedBox(width: 8),
                          Text('الملف الشخصي'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'logout',
                      child: Row(
                        children: [
                          Icon(Icons.logout, size: 20, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('تسجيل الخروج'),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }
            // Not logged in - show login button
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: TextButton(
                onPressed: () => context.go('/admin/login'),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.login, size: 18),
                    const SizedBox(width: 6),
                    if (!isMobile) const Text('تسجيل الدخول'),
                  ],
                ),
              ),
            );
          },
        ),
        SizedBox(width: isMobile ? 8 : 16),
      ],
    );
  }

  Widget _buildCartIconWithBadge(BuildContext context) {
    final cartRepo = context.watch<CartRepository>();
    final itemCount = cartRepo.itemCount;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          icon: const Icon(Icons.shopping_cart_outlined, color: AppColors.textPrimary),
          onPressed: () => context.go('/checkout'),
        ),
        if (itemCount > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              constraints: const BoxConstraints(
                minWidth: 16,
                minHeight: 16,
              ),
              child: Text(
                '$itemCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNavLink(BuildContext context, String title, String route) {
    return TextButton(
      onPressed: () => context.go(route),
      style: TextButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: Text(
        title,
        style: AppTextStyles.bodyMedium.copyWith(
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  // ==================== Hero Section ====================
  Widget _buildHeroSection(BuildContext context, bool isMobile) {
    return Container(
      height: isMobile ? 200 : 400,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: const AssetImage(
            'assets/images/imageforbackground.png',
          ),
          fit: BoxFit.cover,
         
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.center,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.15),
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: isMobile ? 24 : 48),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
              /*   Text(
                  'تفاصيل بسيطة، بس بتفرق في حضورك.',
                  style: isMobile
                      ? AppTextStyles.headlineLarge.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          height: 1.3,
                        )
                      : AppTextStyles.displaySmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 56,
                          height: 1.2,
                        ),
                  textAlign: TextAlign.center,
                ),
               */
/* 
                ElevatedButton(
                  onPressed: _scrollToProducts,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(96, 26, 26, 26),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 24 : 40,
                      vertical: isMobile ? 8 : 12,
                    ),
                    textStyle: isMobile
                        ? AppTextStyles.titleSmall
                        : AppTextStyles.titleLarge,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(200),
                    ),
                    elevation: 4,
                  ),
                  child: const Text('استكشف المنتجات'),
                ),
    
                    const SizedBox(height: 12),
 */
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==================== Categories Section ====================
  Widget _buildCategoriesSection(BuildContext context, bool isMobile, bool isTablet) {
    final categories = [
      {'name': 'الكل', 'value': 'all', 'icon': Icons.grid_view},
      {'name': 'ساعات', 'value': 'watches', 'icon': Icons.watch_outlined},
      {'name': 'أحزمة', 'value': 'belts', 'icon': Icons.settings_ethernet},
      {'name': 'محافظ', 'value': 'wallets', 'icon': Icons.account_balance_wallet_outlined},
      {'name': 'حقائب', 'value': 'bags', 'icon': Icons.shopping_bag_outlined},
      {'name': 'ملابس', 'value': 'clothing', 'icon': Icons.checkroom_outlined},
      {'name': 'عروض', 'value': 'offers', 'icon': Icons.local_offer_outlined},
    ];

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 16 : 24,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(
          bottom: BorderSide(
            color: AppColors.border,
            width: 1,
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: categories.map((category) {
            final isSelected = _selectedCategory == category['value'];
            return Padding(
              padding: const EdgeInsets.only(left: 12),
              child: _buildCategoryChip(
                context,
                category['name'] as String,
                category['value'] as String,
                category['icon'] as IconData,
                isSelected,
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(
    BuildContext context,
    String name,
    String value,
    IconData icon,
    bool isSelected,
  ) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedCategory = value;
        });
        _resetAndLoad();
      },
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1A1A1A) : AppColors.background,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? const Color(0xFF1A1A1A) : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : AppColors.textPrimary,
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Offer Banner ====================
  Widget _buildOfferBanner(BuildContext context, bool isMobile) {
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 24 : 40,
      ),
      padding: EdgeInsets.all(isMobile ? 32 : 64),
      decoration: BoxDecoration(
        color: AppColors.primaryAccent,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadowMedium,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_offer, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                'عرض خاص',
                style: isMobile
                    ? AppTextStyles.headlineMedium.copyWith(color: Colors.white)
                    : AppTextStyles.headlineLarge.copyWith(color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'خصم 10% على جميع المنتجات',
            style: isMobile
                ? AppTextStyles.titleLarge.copyWith(color: Colors.white70)
                : AppTextStyles.displaySmall.copyWith(
                    color: Colors.white70,
                    fontSize: 32,
                  ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '٣٠+ منتجاً متنوعاً',
            style: AppTextStyles.bodyLarge.copyWith(color: Colors.white60),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _scrollToProducts,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primaryAccent,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 24 : 40,
                vertical: isMobile ? 14 : 18,
              ),
              textStyle: AppTextStyles.titleMedium,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text('تسوق الآن'),
          ),
        ],
      ),
    );
  }

  // ==================== Featured Products ====================
  Widget _buildFeaturedProducts(BuildContext context, bool isMobile, bool isTablet) {
    return Padding(
      key: _productsKey,
      padding: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 48,
        vertical: isMobile ? 48 : 80,
      ),
      child: Column(
        children: [
          Text(
            'منتجات مميزة ومختارة بعناية',
            style: isMobile
                ? AppTextStyles.headlineMedium
                : AppTextStyles.headlineLarge.copyWith(fontSize: 40),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          
          // Products Grid
          _buildProductsGrid(context, isMobile, isTablet),
        ],
      ),
    );
  }

  Widget _buildProductsGrid(BuildContext context, bool isMobile, bool isTablet) {
    // Show loading state on initial load
    if (_initialLoad && _products.isEmpty) {
      return GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
        crossAxisSpacing: isMobile ? 12 : 20,
        mainAxisSpacing: isMobile ? 12 : 20,
        childAspectRatio: isMobile ? 0.7 : 0.75,
        children: List.generate(
          8,
          (index) => const ProductCardSkeleton(),
        ),
      );
    }

    // Filter products by search query
    final filteredProducts = _searchQuery.isEmpty
        ? _products
        : _products.where((product) {
            final searchLower = _searchQuery.toLowerCase();
            return product.nameAr.toLowerCase().contains(searchLower) ||
                   product.name.toLowerCase().contains(searchLower) ||
                   product.descriptionAr.toLowerCase().contains(searchLower);
          }).toList();

    // Show message if no results
    if (filteredProducts.isEmpty && !_isLoadingMore) {
      return Center(
        child: Column(
          children: [
            const SizedBox(height: 48),
            Icon(
              _searchQuery.isNotEmpty ? Icons.search_off : Icons.shopping_bag_outlined,
              size: 80,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 16),
            Text(
              _searchQuery.isNotEmpty
                  ? 'لا توجد نتائج للبحث عن "$_searchQuery"'
                  : 'لا توجد منتجات حالياً',
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (_searchQuery.isNotEmpty) ...[
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  setState(() {
                    _searchQuery = '';
                    _searchController.clear();
                  });
                },
                child: const Text('مسح البحث'),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
            crossAxisSpacing: isMobile ? 12 : 20,
            mainAxisSpacing: isMobile ? 12 : 20,
            childAspectRatio: isMobile ? 0.65 : 0.75,
          ),
          itemCount: filteredProducts.length,
          itemBuilder: (context, index) {
            return ProductCard(
              product: filteredProducts[index],
              showAddToCart: false,
            );
          },
        ),
        
        // Loading indicator at bottom
        if (_isLoadingMore)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          ),
        
        // No more products message
        if (!_hasMore && _products.isNotEmpty && _searchQuery.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              'تم عرض جميع المنتجات',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }


  // ==================== Footer ====================
  Widget _buildFooter(BuildContext context, bool isMobile) {
    return Container(
      color: AppColors.darkFooter,
      padding: EdgeInsets.all(isMobile ? 32 : 64),
      child: Column(
        children: [
          // Logo Section
        
          // FAQ Section
          _buildFAQSection(context, isMobile),
          
          SizedBox(height: isMobile ? 32 : 48),
          
          Container(
            height: 1,
            color: Colors.white24,
          ),
          
          SizedBox(height: isMobile ? 24 : 32),
          
          Text(
            '© 2024 ENZU STORE - جميع الحقوق محفوظة',
            style: AppTextStyles.bodyMedium.copyWith(
              color: Colors.white60,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFAQSection(BuildContext context, bool isMobile) {
    final faqs = [
      {
        'question': 'ما هي سياسة الاسترجاع؟',
        'answer': 'يمكنك استرجاع المنتجات خلال 14 يوماً من تاريخ الاستلام، بشرط أن يكون المنتج في حالته الأصلية ولم يتم استخدامه، مع الاحتفاظ بالفاتورة والعبوة الأصلية.',
      },
      {
        'question': 'كم يستغرق التوصيل؟',
        'answer': 'التوصيل لجميع المحافظات: من 2 إلى 4 أيام عمل. يتم التواصل معك لتأكيد الطلب وموعد التسليم.',
      },
      /* {
        'question': 'هل المنتجات أصلية؟',
        'answer': 'جميع منتجاتنا أصلية 100% ونوفر ضمان الجودة على كل القطع. نحن نتعامل مع موردين موثوقين ونضمن لك منتجات عالية الجودة.',
      }, */
      {
        'question': 'ما هي طرق الدفع المتاحة؟',
        'answer': 'نوفر الدفع عند الاستلام (COD) لجميع المحافظات. يمكنك الدفع نقداً للمندوب عند استلام طلبك بكل سهولة وأمان.',
      },
      {
        'question': 'كيف أتواصل مع خدمة العملاء؟',
        'answer': 'يمكنك التواصل معنا عبر الواتساب من خلال الزر الأخضر أسفل الشاشة.',
      },
      {
        'question': 'هل يمكن تغيير أو تعديل الطلب؟',
        'answer': 'يمكنك تعديل أو إلغاء طلبك قبل تأكيد الطلب من فريق خدمة العملاء. بمجرد تأكيد الطلب، لا يمكن إجراء أي تعديلات عليه. للتعديل، تواصل معنا مباشرة عبر الواتساب.',
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الأسئلة الشائعة',
          style: (isMobile ? AppTextStyles.titleLarge : AppTextStyles.headlineMedium).copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        SizedBox(height: isMobile ? 16 : 24),
        ...faqs.map((faq) => _buildFAQItem(
          context,
          faq['question']!,
          faq['answer']!,
          isMobile,
        )).toList(),
      ],
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer, bool isMobile) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white24),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          expansionTileTheme: const ExpansionTileThemeData(
            iconColor: Colors.white70,
            collapsedIconColor: Colors.white70,
          ),
        ),
        child: ExpansionTile(
          tilePadding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 20,
            vertical: 4,
          ),
          title: Text(
            question,
            style: AppTextStyles.bodyLarge.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: isMobile ? 15 : 16,
            ),
          ),
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(isMobile ? 16 : 20),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white12),
                ),
              ),
              child: Text(
                answer,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: Colors.white70,
                  height: 1.6,
                  fontSize: isMobile ? 14 : 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== Loyalty Points Card ====================
  Widget _buildLoyaltyPointsCard(BuildContext context) {
    final loyaltyRepo = context.read<LoyaltyPointsRepository>();

    return StreamBuilder(
      stream: loyaltyRepo.watchLoyaltyPoints(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final loyaltyPoints = snapshot.data!;

        return GestureDetector(
          onTap: () => context.go('/loyalty'),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.orange.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.stars,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                // Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'نقاط الولاء',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        loyaltyPoints.canRedeem
                            ? 'لديك ${loyaltyPoints.availablePoints} نقطة - يمكنك الاستبدال! 🎁'
                            : '${loyaltyPoints.availablePoints} نقطة',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                // Arrow
                const Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
