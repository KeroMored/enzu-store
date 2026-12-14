import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/widgets/product_card.dart';
import '../../../../core/widgets/shimmer_loading.dart';
import '../../../../data/models/product_model.dart';

/// صفحة عرض العروض المجمعة فقط (Bundle Products)
class BundlesPage extends StatefulWidget {
  const BundlesPage({super.key});

  @override
  State<BundlesPage> createState() => _BundlesPageState();
}

class _BundlesPageState extends State<BundlesPage> {
  final ScrollController _scrollController = ScrollController();
  final List<ProductModel> _bundles = [];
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
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent * 0.8) {
      if (!_isLoadingMore && _hasMore) {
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
          .where('isBundle', isEqualTo: true) // ✨ فقط العروض المجمعة
          .where('stock', isGreaterThan: 0);
      
      query = query.orderBy('stock', descending: false)
                   .orderBy('createdAt', descending: true);

      if (_lastDocument != null) {
        query = query.startAfterDocument(_lastDocument!);
      }

      final snapshot = await query.limit(_pageSize).get();

      if (snapshot.docs.isEmpty) {
        setState(() {
          _hasMore = false;
          _isLoadingMore = false;
          _initialLoad = false;
        });
        return;
      }

      final newBundles = snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();

      setState(() {
        _bundles.addAll(newBundles);
        _lastDocument = snapshot.docs.last;
        _hasMore = snapshot.docs.length == _pageSize;
        _isLoadingMore = false;
        _initialLoad = false;
      });
    } catch (e, stackTrace) {
      print('❌ خطأ في تحميل العروض المجمعة: $e');
      print('📍 Stack trace: $stackTrace');
      
      setState(() {
        _isLoadingMore = false;
        _initialLoad = false;
      });
    }
  }

  Future<void> _resetAndLoad() async {
    setState(() {
      _bundles.clear();
      _lastDocument = null;
      _hasMore = true;
      _initialLoad = true;
    });
    await _loadMore();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: const Text(
          'العروض',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _resetAndLoad,
        color: AppColors.primaryAccent,
        backgroundColor: AppColors.surface,
        child: _buildBody(isMobile, isTablet),
      ),
    );
  }

  Widget _buildBody(bool isMobile, bool isTablet) {
    // Show loading state on initial load
    if (_initialLoad && _bundles.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(isMobile ? 16 : 48),
        child: GridView.count(
          crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
          crossAxisSpacing: isMobile ? 12 : 20,
          mainAxisSpacing: isMobile ? 12 : 20,
          childAspectRatio: isMobile ? 0.7 : 0.75,
          children: List.generate(
            8,
            (index) => const ProductCardSkeleton(),
          ),
        ),
      );
    }

    // Show message if no bundles
    if (_bundles.isEmpty && !_isLoadingMore) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.card_giftcard_outlined,
              size: 80,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد عروض حالياً',
              style: AppTextStyles.titleLarge.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'ترقب عروضنا الجديدة قريباً!',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        // Header
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.all(isMobile ? 16 : 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.card_giftcard,
                        color: AppColors.primaryAccent,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'العروض الحصرية',
                            style: isMobile
                                ? AppTextStyles.headlineSmall
                                : AppTextStyles.headlineMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'وفر أكثر باختيار عروضنا الخاصة',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${_bundles.length} ${_bundles.length == 1 ? 'عرض' : 'عروض'} متوفرة',
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bundles Grid
        SliverPadding(
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 16 : 48,
            vertical: 16,
          ),
          sliver: SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
              crossAxisSpacing: isMobile ? 12 : 20,
              mainAxisSpacing: isMobile ? 12 : 20,
              childAspectRatio: isMobile ? 0.65 : 0.75,
            ),
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                return ProductCard(
                  product: _bundles[index],
                  showAddToCart: false,
                );
              },
              childCount: _bundles.length,
            ),
          ),
        ),

        // Loading indicator at bottom
        if (_isLoadingMore)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),

        // No more bundles message
        if (!_hasMore && _bundles.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'تم عرض جميع العروض المتاحة',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),

        // Bottom spacing
        const SliverToBoxAdapter(
          child: SizedBox(height: 80),
        ),
      ],
    );
  }
}
