import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/optimized_image.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/repositories/cart_repository.dart';
import '../../../../core/widgets/floating_cart_button.dart';
import '../../../../core/widgets/floating_whatsapp_button.dart';
import '../../../../core/widgets/shimmer_loading.dart';

class NewProductDetailsPage extends StatefulWidget {
  final String productId;

  const NewProductDetailsPage({super.key, required this.productId});

  @override
  State<NewProductDetailsPage> createState() => _NewProductDetailsPageState();
}

class _NewProductDetailsPageState extends State<NewProductDetailsPage> {
  int _selectedImageIndex = 0;
  int _quantity = 1;
  List<String?> _selectedColors = [null]; // List of colors, one per quantity
  String? _selectedSize;
  late Future<ProductModel?> _productFuture;

  @override
  void initState() {
    super.initState();
    _productFuture = context.read<ProductRepository>().getProductById(widget.productId);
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
          FutureBuilder<ProductModel?>(
            future: _productFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Scaffold(
                  appBar: _buildAppBar(context, isMobile, null),
                  body: ProductDetailsSkeleton(isMobile: isMobile),
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Scaffold(
                  appBar: _buildAppBar(context, isMobile, null),
                  body: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 64, color: AppColors.error),
                        const SizedBox(height: 16),
                        Text('المنتج غير موجود', style: AppTextStyles.titleLarge),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => context.go('/'),
                          child: const Text('العودة للصفحة الرئيسية'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final product = snapshot.data!;
              return Scaffold(
                backgroundColor: AppColors.background,
                appBar: _buildAppBar(context, isMobile, product),
                body: SingleChildScrollView(
                  child: isMobile
                      ? _buildMobileLayout(context, product)
                      : _buildDesktopLayout(context, product, isTablet),
                ),
              );
            },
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

  AppBar _buildAppBar(BuildContext context, bool isMobile, ProductModel? product) {
    return AppBar(
      backgroundColor: AppColors.surface,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
        onPressed: () => context.go('/'),
      ),
      title: isMobile
          ? null
          : Text('تفاصيل المنتج', style: AppTextStyles.titleLarge),
    );
  }

  // ==================== Mobile Layout ====================
  Widget _buildMobileLayout(BuildContext context, ProductModel product) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Main Image
        _buildMainImage(product, true),

        // Thumbnails
        _buildThumbnails(product, true),

        // Product Info
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title
              Text(product.nameAr, style: AppTextStyles.headlineSmall),
              const SizedBox(height: 8),

              // Price
              Row(
                children: [
                  Text(
                    '${product.price.toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
                    style: AppTextStyles.headlineMedium.copyWith(
                      color: AppColors.primaryAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (product.originalPrice != null && product.originalPrice! > product.price)
                    Text(
                      '${product.originalPrice!.toStringAsFixed(0)} ${AppConstants.currencySymbolAr}',
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.textSecondary,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),

              // Stock Status
              _buildStockBadge(product),
              const SizedBox(height: 24),

              // Description
              Text('الوصف', style: AppTextStyles.titleMedium),
              const SizedBox(height: 8),
              Text(
                product.descriptionAr,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 24),

              // Color Selection
              _buildColorSelection(product),
              if (product.availableColors.isNotEmpty) const SizedBox(height: 24),

              // Size Selection
              _buildSizeSelection(product),
              if (product.availableSizes.isNotEmpty) const SizedBox(height: 24),

              // Quantity
              _buildQuantitySelector(true),
              const SizedBox(height: 32),

              // Add to Cart Button
              SizedBox(
                width: double.infinity,
                child: Row(
                  children: [
                    // Add to Cart Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _addToCart(context, product, false),
                        icon: const Icon(Icons.shopping_cart, size: 20),
                        label: const Text('أضف للسلة'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.surface,
                          foregroundColor: AppColors.primaryAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: AppTextStyles.buttonMedium,
                          side: const BorderSide(color: AppColors.primaryAccent, width: 2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Buy Now Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _addToCart(context, product, true),
                        icon: const Icon(Icons.bolt, size: 20),
                        label: const Text('طلب المنتج'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          textStyle: AppTextStyles.buttonMedium,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ],
    );
  }

  // ==================== Desktop Layout ====================
  Widget _buildDesktopLayout(BuildContext context, ProductModel product, bool isTablet) {
    return Padding(
      padding: EdgeInsets.all(isTablet ? 32 : 64),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Side - Images
          Expanded(
            flex: isTablet ? 1 : 2,
            child: Column(
              children: [
                _buildMainImage(product, false),
                const SizedBox(height: 16),
                _buildThumbnails(product, false),
              ],
            ),
          ),
          SizedBox(width: isTablet ? 32 : 64),

          // Right Side - Details
          Expanded(
            flex: 1,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(product.nameAr, style: AppTextStyles.displaySmall.copyWith(fontSize: 36)),
                const SizedBox(height: 16),

                // Price
                Row(
                  children: [
                    Text(
                      '\$${product.price.toStringAsFixed(0)}',
                      style: AppTextStyles.displaySmall.copyWith(
                        color: AppColors.primaryAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 40,
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (product.originalPrice != null && product.originalPrice! > product.price)
                      Text(
                        '\$${product.originalPrice!.toStringAsFixed(0)}',
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.textSecondary,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                // Stock Status
                _buildStockBadge(product),
                const SizedBox(height: 32),

                // Description
                Text('الوصف', style: AppTextStyles.headlineSmall),
                const SizedBox(height: 12),
                Text(
                  product.descriptionAr,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.8,
                  ),
                ),
                const SizedBox(height: 32),

                // Color Selection
                _buildColorSelection(product),
                if (product.availableColors.isNotEmpty) const SizedBox(height: 32),

                // Size Selection
                _buildSizeSelection(product),
                if (product.availableSizes.isNotEmpty) const SizedBox(height: 32),

                // Quantity
                _buildQuantitySelector(false),
                const SizedBox(height: 40),

                // Add to Cart Button
                SizedBox(
                  width: double.infinity,
                  child: Row(
                    children: [
                      // Add to Cart Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _addToCart(context, product, false),
                          icon: const Icon(Icons.shopping_cart, size: 20),
                          label: const Text('أضف للسلة'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.surface,
                            foregroundColor: AppColors.primaryAccent,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            textStyle: AppTextStyles.buttonLarge,
                            side: const BorderSide(color: AppColors.primaryAccent, width: 2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Buy Now Button
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _addToCart(context, product, true),
                          icon: const Icon(Icons.bolt, size: 20),
                          label: const Text('طلب المنتج'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            textStyle: AppTextStyles.buttonLarge,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==================== Components ====================
  Widget _buildMainImage(ProductModel product, bool isMobile) {
    final imageUrl = product.images.isNotEmpty
        ? product.images[_selectedImageIndex]
        : 'https://via.placeholder.com/600';

    return GestureDetector(
      onTap: () {
        // Open fullscreen image viewer
        _showFullscreenImage(context, imageUrl);
      },
      child: Container(
        height: isMobile ? 400 : 600,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: OptimizedImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover, // Changed back to cover to fill the container
            errorWidget: Container(
              color: AppColors.primaryLight,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.broken_image_outlined,
                    size: 80,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'فشل تحميل الصورة',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.error,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'اضغط للتكبير',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnails(ProductModel product, bool isMobile) {
    if (product.images.length <= 1) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 16), // مسافة بين الصورة الكبيرة والصور الصغيرة
      height: isMobile ? 80 : 120,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        itemCount: product.images.length,
        itemBuilder: (context, index) {
          final isSelected = index == _selectedImageIndex;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedImageIndex = index;
              });
            },
            child: Container(
              width: isMobile ? 80 : 120,
              margin: const EdgeInsets.only(left: 12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppColors.primaryAccent : AppColors.border,
                  width: isSelected ? 3 : 1,
                ),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: AppColors.primaryAccent.withOpacity(0.3),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ] : null,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: OptimizedImage(
                  imageUrl: product.images[index],
                  fit: BoxFit.cover,
                  errorWidget: Container(
                    color: AppColors.primaryLight,
                    child: const Icon(
                      Icons.broken_image_outlined,
                      color: AppColors.error,
                      size: 40,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStockBadge(ProductModel product) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: product.isInStock ? AppColors.successLight : AppColors.errorLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: product.isInStock ? AppColors.success : AppColors.error,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            product.isInStock ? Icons.check_circle : Icons.cancel,
            size: 20,
            color: product.isInStock ? AppColors.success : AppColors.error,
          ),
          const SizedBox(width: 8),
          Text(
            product.isInStock ? 'متوفر في المخزون' : 'غير متوفر',
            style: AppTextStyles.bodyMedium.copyWith(
              color: product.isInStock ? AppColors.success : AppColors.error,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorSelection(ProductModel product) {
    // Only show if product has colors
    if (!product.availableColors.isNotEmpty) {
      return const SizedBox.shrink();
    }

    // Map color names to Color objects
    const colorMap = {
      'أسود': Color(0xFF000000),
      'بني': Color(0xFF8B4513),
      'هافان': Color(0xFFD2691E),
      'ذهبي': Color(0xFFFFD700),
      'فضي': Color(0xFFC0C0C0),
      'كحلي': Color(0xFF000080),
      'أبيض': Color(0xFFFFFFFF),
      'رمادي': Color(0xFF808080),
      'بيج': Color(0xFFF5F5DC),
      'أحمر': Color(0xFFFF0000),
      'أزرق': Color(0xFF0000FF),
      'أخضر': Color(0xFF008000),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('اختر اللون لكل قطعة', style: AppTextStyles.titleMedium),
        const SizedBox(height: 16),
        
        // Show color selector for each quantity
        ...List.generate(_quantity, (index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedColors[index] != null 
                    ? AppColors.primaryAccent 
                    : AppColors.border,
                width: _selectedColors[index] != null ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'القطعة ${index + 1}',
                        style: AppTextStyles.labelSmall.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    if (_selectedColors[index] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.successLight,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: AppColors.success),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle,
                              size: 16,
                              color: AppColors.success,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _selectedColors[index]!,
                              style: AppTextStyles.labelSmall.copyWith(
                                color: AppColors.success,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: product.availableColors.map((colorName) {
                    final color = colorMap[colorName] ?? Colors.grey;
                    final isSelected = _selectedColors[index] == colorName;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedColors[index] = colorName;
                        });
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? AppColors.primaryAccent : AppColors.border,
                                width: isSelected ? 3 : 1,
                              ),
                              boxShadow: isSelected ? [
                                BoxShadow(
                                  color: AppColors.primaryAccent.withOpacity(0.3),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                ),
                              ] : null,
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    color: color.computeLuminance() > 0.5 ? Colors.black : Colors.white,
                                    size: 24,
                                  )
                                : null,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            colorName,
                            style: AppTextStyles.labelSmall.copyWith(
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildSizeSelection(ProductModel product) {
    // Only show if product has sizes
    if (!product.availableSizes.isNotEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('المقاس', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          children: product.availableSizes.map((size) {
            final isSelected = _selectedSize == size;

            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSize = size;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryAccent : AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? AppColors.primaryAccent : AppColors.border,
                  ),
                ),
                child: Text(
                  size,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الكمية', style: AppTextStyles.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: () {
                if (_quantity > 1) {
                  setState(() {
                    _quantity--;
                    // Remove last color from list
                    if (_selectedColors.length > _quantity) {
                      _selectedColors.removeLast();
                    }
                  });
                }
              },
              icon: const Icon(Icons.remove),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
            Container(
              width: isMobile ? 60 : 80,
              alignment: Alignment.center,
              child: Text(
                '$_quantity',
                style: AppTextStyles.titleLarge.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              onPressed: () {
                setState(() {
                  _quantity++;
                  // Add null color to list for new item
                  _selectedColors.add(null);
                });
              },
              icon: const Icon(Icons.add),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _addToCart(BuildContext context, ProductModel product, bool goToCheckout) async {
    if (!product.isInStock) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('هذا المنتج غير متوفر حالياً'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Check if product has colors and user needs to select them
    if (product.availableColors.isNotEmpty) {
      // Check if all colors are selected
      bool hasUnselectedColors = _selectedColors.any((color) => color == null);
      
      if (hasUnselectedColors) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('الرجاء اختيار اللون لكل قطعة'),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    final cartRepo = context.read<CartRepository>();
    
    try {
      // Add product to cart with selected colors
      if (product.availableColors.isNotEmpty) {
        await cartRepo.addToCartWithColors(product, _selectedColors);
      } else {
        // If no colors available, add normally
        await cartRepo.addToCart(product, quantity: _quantity);
      }
      
      if (!context.mounted) return;
      
      if (goToCheckout) {
        // Go directly to checkout
        context.go('/checkout');
      } else {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('تم إضافة ${product.nameAr} إلى السلة'),
            backgroundColor: AppColors.success,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في إضافة المنتج: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  // Fullscreen Image Viewer
  void _showFullscreenImage(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => GestureDetector(
        onTap: () => Navigator.of(context).pop(), // Close on tap
        child: Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fullscreen Image
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Center(
                  child: OptimizedImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    errorWidget: Container(
                      color: Colors.black,
                      child: const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.broken_image_outlined,
                              size: 80,
                              color: Colors.white54,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'فشل تحميل الصورة',
                              style: TextStyle(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              
              // Close Button
              Positioned(
                top: 40,
                right: 20,
                child: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              
              // Instructions
              Positioned(
                bottom: 40,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  color: Colors.black54,
                  child: const Text(
                    'اضغط في أي مكان للإغلاق • استخدم إصبعين للتكبير والتصغير',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
