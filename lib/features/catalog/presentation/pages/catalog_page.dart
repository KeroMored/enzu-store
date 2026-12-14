import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/product_grid.dart';
import '../../../../core/widgets/animated_cart_badge.dart';
import '../../../../core/widgets/floating_cart_button.dart';
import '../../../../core/widgets/floating_whatsapp_button.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../cart/presentation/cubits/cart_cubit.dart';
import '../../../cart/presentation/cubits/cart_state.dart';
import '../cubits/catalog_cubit.dart';
import '../cubits/catalog_state.dart';

class CatalogPage extends StatefulWidget {
  final String? categoryId;

  const CatalogPage({super.key, this.categoryId});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String? _selectedCategory;
  double? _minPrice;
  double? _maxPrice;
  String _sortBy = 'newest';
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.categoryId;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CatalogCubit>().loadProducts(category: _selectedCategory);
    });

    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent * 0.9) {
      context.read<CatalogCubit>().loadMore();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _buildAppBar(context),
      body: Stack(
        children: [
          Column(
            children: [
              _buildSearchBar(),
              if (_showFilters) _buildFiltersPanel(),
              Expanded(
                child: BlocBuilder<CatalogCubit, CatalogState>(
                  builder: (context, state) {
                    if (state is CatalogLoading) {
                      return _buildLoadingState();
                    }

                    if (state is CatalogError) {
                      return _buildErrorState(state.message);
                    }

                    if (state is CatalogEmpty) {
                      return _buildEmptyState(state.hasFilters);
                    }

                    if (state is CatalogLoaded || state is CatalogLoadingMore) {
                      final products = state is CatalogLoaded
                          ? state.products
                          : (state as CatalogLoadingMore).currentProducts;

                      return ResponsiveContainer(
                        child: SingleChildScrollView(
                          controller: _scrollController,
                      padding: EdgeInsets.all(
                        isMobile ? AppSpacing.md : AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildResultsHeader(products.length, state),
                          const SizedBox(height: AppSpacing.lg),
                          ProductGrid(products: products),
                          if (state is CatalogLoadingMore) ...[
                            const SizedBox(height: AppSpacing.lg),
                            const Center(
                              child: CircularProgressIndicator(
                                color: AppColors.primaryAccent,
                              ),
                            ),
                          ],
                          if (state is CatalogLoaded &&
                              !state.hasMore &&
                              products.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.xl),
                            Center(
                              child: Text(
                                'لا توجد منتجات أخرى',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                          const SizedBox(height: AppSpacing.xxl),
                        ],
                      ),
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
          
          // Floating Buttons
          const FloatingWhatsAppButton(
            phoneNumber: '+201201470682',
            message: 'مرحباً، أريد الاستفسار عن منتجاتكم',
          ),
          const FloatingCartButton(),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      title: Text(
        _selectedCategory != null
            ? _getCategoryName(_selectedCategory!)
            : 'جميع المنتجات',
        style: AppTextStyles.titleLarge,
      ),
      actions: [
        IconButton(
          icon: Icon(
            _showFilters ? Icons.filter_list : Icons.filter_list_outlined,
            color: _showFilters
                ? AppColors.primaryAccent
                : AppColors.textPrimary,
          ),
          onPressed: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          tooltip: 'تصفية',
        ),
        PopupMenuButton<String>(
          icon: const Icon(Icons.sort, color: AppColors.textPrimary),
          tooltip: 'ترتيب',
          onSelected: (value) {
            setState(() {
              _sortBy = value;
            });
            context.read<CatalogCubit>().sortProducts(value);
          },
          itemBuilder: (context) => [
            _buildSortMenuItem('newest', 'الأحدث'),
            _buildSortMenuItem('oldest', 'الأقدم'),
            _buildSortMenuItem('price_low', 'السعر: من الأقل'),
            _buildSortMenuItem('price_high', 'السعر: من الأعلى'),
          ],
        ),
        BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            int itemCount = 0;
            if (cartState is CartLoaded) {
              itemCount = cartState.cart.totalItems;
            }

            return AnimatedCartBadge(
              itemCount: itemCount,
              onTap: () {
                context.go('/checkout');
              },
            );
          },
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
    );
  }

  PopupMenuItem<String> _buildSortMenuItem(String value, String label) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          if (_sortBy == value)
            const Icon(Icons.check, size: 20, color: AppColors.primaryAccent)
          else
            const SizedBox(width: 20),
          const SizedBox(width: AppSpacing.xs),
          Text(label),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ResponsiveContainer(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _searchController,
                onSubmitted: (value) {
                  // Search when user presses Enter
                  if (value.trim().isNotEmpty) {
                    context.read<CatalogCubit>().searchProducts(value);
                  } else {
                    context.read<CatalogCubit>().loadProducts(
                      category: _selectedCategory,
                    );
                  }
                },
                decoration: InputDecoration(
                  hintText: 'ابحث عن منتج...',
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textDisabled,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            context.read<CatalogCubit>().loadProducts(
                              category: _selectedCategory,
                            );
                            setState(() {});
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppColors.background,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.zero,
                    borderSide: BorderSide(color: AppColors.primaryAccent, width: 1),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                ),
                style: AppTextStyles.bodyMedium,
              ),
            ),
            const SizedBox(width: 8),
            // Search Button (ElevatedButton)
            ElevatedButton.icon(
              onPressed: () {
                final query = _searchController.text.trim();
                if (query.isNotEmpty) {
                  context.read<CatalogCubit>().searchProducts(query);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('الرجاء كتابة كلمة للبحث'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.search, size: 20),
              label: const Text('بحث'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFiltersPanel() {
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: ResponsiveContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Category Filter
            Text('الفئة', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: [
                _buildFilterChip('الكل', _selectedCategory == null, () {
                  setState(() => _selectedCategory = null);
                  context.read<CatalogCubit>().filterByCategory(null);
                }),
                ..._getCategories().map(
                  (cat) => _buildFilterChip(
                    cat['name'] as String,
                    _selectedCategory == cat['id'],
                    () {
                      setState(() => _selectedCategory = cat['id'] as String);
                      context.read<CatalogCubit>().filterByCategory(
                        cat['id'] as String,
                      );
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Price Range
            Text('نطاق السعر', style: AppTextStyles.titleSmall),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'من',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                    ),
                    onChanged: (value) {
                      _minPrice = double.tryParse(value);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                const Text('-'),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: 'إلى',
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.zero,
                        borderSide: BorderSide(color: AppColors.border),
                      ),
                    ),
                    onChanged: (value) {
                      _maxPrice = double.tryParse(value);
                    },
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ElevatedButton(
                  onPressed: () {
                    context.read<CatalogCubit>().filterByPriceRange(
                      _minPrice,
                      _maxPrice,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                  ),
                  child: const Text('تطبيق'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),

            // Clear Filters
            if (_hasActiveFilters())
              TextButton.icon(
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _minPrice = null;
                    _maxPrice = null;
                    _searchController.clear();
                  });
                  context.read<CatalogCubit>().clearFilters();
                },
                icon: const Icon(Icons.clear_all, size: 18),
                label: const Text('مسح الفلاتر'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryAccent : AppColors.background,
          border: Border.all(
            color: isSelected ? AppColors.primaryAccent : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: isSelected ? AppColors.textInverse : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }

  Widget _buildResultsHeader(int count, CatalogState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'عرض $count منتج',
          style: AppTextStyles.bodyMedium.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        if (_hasActiveFilters())
          TextButton.icon(
            onPressed: () {
              setState(() {
                _selectedCategory = null;
                _minPrice = null;
                _maxPrice = null;
                _searchController.clear();
                _showFilters = false;
              });
              context.read<CatalogCubit>().clearFilters();
            },
            icon: const Icon(Icons.clear_all, size: 18),
            label: const Text('مسح'),
          ),
      ],
    );
  }

  Widget _buildLoadingState() {
    final screenWidth = MediaQuery.of(context).size.width;
    final columnCount = AppBreakpoints.getProductGridColumns(context);
    final gridSpacing = screenWidth >= AppBreakpoints.desktop ? 24.0 : 16.0;
    
    return ResponsiveContainer(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columnCount,
            childAspectRatio: 0.65,
            crossAxisSpacing: gridSpacing,
            mainAxisSpacing: gridSpacing,
          ),
          itemCount: 8,
          itemBuilder: (context, index) => const ProductCardSkeleton(),
        ),
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.error),
            const SizedBox(height: AppSpacing.md),
            Text('حدث خطأ', style: AppTextStyles.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton(
              onPressed: () {
                context.read<CatalogCubit>().loadProducts(
                  category: _selectedCategory,
                );
              },
              child: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool hasFilters) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              hasFilters ? Icons.search_off : Icons.inventory_2_outlined,
              size: 80,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              hasFilters ? 'لا توجد نتائج' : 'لا توجد منتجات',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              hasFilters
                  ? 'جرب تغيير معايير البحث'
                  : 'يرجى إضافة منتجات من لوحة الإدارة',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (hasFilters) ...[
              const SizedBox(height: AppSpacing.lg),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _selectedCategory = null;
                    _minPrice = null;
                    _maxPrice = null;
                    _searchController.clear();
                    _showFilters = false;
                  });
                  context.read<CatalogCubit>().clearFilters();
                },
                child: const Text('مسح الفلاتر'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  bool _hasActiveFilters() {
    return _selectedCategory != null ||
        _minPrice != null ||
        _maxPrice != null ||
        _searchController.text.isNotEmpty;
  }

  List<Map<String, String>> _getCategories() {
    return [
      {'id': 'watches_men', 'name': 'ساعات رجالي'},
      {'id': 'watches_women', 'name': 'ساعات نسائي'},
      {'id': 'bags', 'name': 'حقائب'},
      {'id': 'belts', 'name': 'أحزمة'},
      {'id': 'wallets', 'name': 'محافظ'},
      {'id': 'perfumes', 'name': 'عطور'},
    ];
  }

  String _getCategoryName(String categoryId) {
    final categories = _getCategories();
    return categories.firstWhere(
      (c) => c['id'] == categoryId,
      orElse: () => {'name': categoryId},
    )['name']!;
  }
}
