import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../../../../core/widgets/status_badge.dart';
import '../cubits/product_details_cubit.dart';
import '../cubits/product_details_state.dart';

class ProductDetailsPage extends StatefulWidget {
  final String productId;

  const ProductDetailsPage({super.key, required this.productId});

  @override
  State<ProductDetailsPage> createState() => _ProductDetailsPageState();
}

class _ProductDetailsPageState extends State<ProductDetailsPage> {
  int _selectedImageIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductDetailsCubit>().loadProduct(widget.productId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('تفاصيل المنتج', style: AppTextStyles.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.share_outlined,
              color: AppColors.textPrimary,
            ),
            onPressed: () {},
            tooltip: 'مشاركة',
          ),
          IconButton(
            icon: const Icon(
              Icons.favorite_border,
              color: AppColors.textPrimary,
            ),
            onPressed: () {},
            tooltip: 'إضافة للمفضلة',
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: BlocConsumer<ProductDetailsCubit, ProductDetailsState>(
        listener: (context, state) {
          if (state is ProductDetailsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
          if (state is ProductDetailsAddedToCart) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('تمت إضافة ${state.product.name} للسلة'),
                backgroundColor: AppColors.success,
                action: SnackBarAction(
                  label: 'عرض السلة',
                  textColor: AppColors.textInverse,
                  onPressed: () => context.push('/cart'),
                ),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProductDetailsLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAccent),
            );
          }

          if (state is ProductDetailsError) {
            return _buildErrorState(state.message);
          }

          if (state is ProductDetailsLoaded ||
              state is ProductDetailsAddingToCart ||
              state is ProductDetailsAddedToCart) {
            final product = state is ProductDetailsLoaded
                ? state.product
                : state is ProductDetailsAddingToCart
                ? state.product
                : (state as ProductDetailsAddedToCart).product;

            final loadedState = state is ProductDetailsLoaded ? state : null;

            return _buildProductDetails(context, product, loadedState);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildProductDetails(
    BuildContext context,
    dynamic product,
    ProductDetailsLoaded? loadedState,
  ) {
    final isMobile = AppBreakpoints.isMobile(context);
    final isTablet = AppBreakpoints.isTablet(context);

    if (isMobile || isTablet) {
      return _buildMobileLayout(product, loadedState);
    } else {
      return _buildDesktopLayout(product, loadedState);
    }
  }

  Widget _buildMobileLayout(dynamic product, ProductDetailsLoaded? state) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildImageGallery(product),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: _buildProductInfo(product, state),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(dynamic product, ProductDetailsLoaded? state) {
    return ResponsiveContainer(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: 3, child: _buildImageGallery(product)),
            const SizedBox(width: AppSpacing.xxl),
            Expanded(flex: 2, child: _buildProductInfo(product, state)),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery(dynamic product) {
    final images = product.images as List<String>;
    if (images.isEmpty) {
      return _buildNoImagePlaceholder();
    }

    return Column(
      children: [
        // Main Image
        AspectRatio(
          aspectRatio: 3 / 4,
          child: Container(
            color: AppColors.surface,
            child: CachedNetworkImage(
              imageUrl: images[_selectedImageIndex],
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: AppColors.surfaceVariant,
                child: const Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryAccent,
                  ),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                color: AppColors.surfaceVariant,
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  size: 48,
                  color: AppColors.textDisabled,
                ),
              ),
            ),
          ),
        ),
        if (images.length > 1) ...[
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: 80,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: images.length,
              separatorBuilder: (context, index) =>
                  const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedImageIndex;
                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedImageIndex = index;
                    });
                  },
                  child: Container(
                    width: 80,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isSelected
                            ? AppColors.primaryAccent
                            : AppColors.border,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: CachedNetworkImage(
                      imageUrl: images[index],
                      fit: BoxFit.cover,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildNoImagePlaceholder() {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        color: AppColors.surfaceVariant,
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            size: 80,
            color: AppColors.textDisabled,
          ),
        ),
      ),
    );
  }

  Widget _buildProductInfo(dynamic product, ProductDetailsLoaded? state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status Badge
        if (product.isFeatured || product.stockQuantity == 0)
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              if (product.isFeatured) const StatusBadge.featured(),
              if (product.stockQuantity == 0) const StatusBadge.outOfStock(),
            ],
          ),
        if (product.isFeatured || product.stockQuantity == 0)
          const SizedBox(height: AppSpacing.md),

        // Product Name
        Text(product.name, style: AppTextStyles.displaySmall),
        const SizedBox(height: AppSpacing.sm),

        // Price
        _buildPriceSection(product),
        const SizedBox(height: AppSpacing.lg),

        // Description
        if (product.description.isNotEmpty) ...[
          Text('الوصف', style: AppTextStyles.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Text(
            product.description,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textSecondary,
              height: 1.6,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Stock Status
        _buildStockStatus(product),
        const SizedBox(height: AppSpacing.lg),

        // Quantity Selector
        if (state != null && product.stockQuantity > 0) ...[
          _buildQuantitySelector(state),
          const SizedBox(height: AppSpacing.xl),
        ],

        // Add to Cart Button
        if (product.stockQuantity > 0) _buildAddToCartButton(state),

        const SizedBox(height: AppSpacing.xxl),

        // Additional Info
        _buildAdditionalInfo(product),
      ],
    );
  }

  Widget _buildPriceSection(dynamic product) {
    final hasDiscount = product.discountPrice != null;

    return Row(
      children: [
        Text(
          '${hasDiscount ? product.discountPrice : product.price} ر.س',
          style: AppTextStyles.headlineMedium.copyWith(
            color: AppColors.primaryAccent,
          ),
        ),
        if (hasDiscount) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            '${product.price} ر.س',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.textDisabled,
              decoration: TextDecoration.lineThrough,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          StatusBadge.sale(
            label:
                '-${(((product.price - product.discountPrice) / product.price) * 100).round()}%',
          ),
        ],
      ],
    );
  }

  Widget _buildStockStatus(dynamic product) {
    if (product.stockQuantity == 0) {
      return Row(
        children: [
          const Icon(Icons.cancel_outlined, size: 20, color: AppColors.error),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'غير متوفر',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.error),
          ),
        ],
      );
    }

    if (product.stockQuantity <= 5) {
      return Row(
        children: [
          const Icon(
            Icons.warning_amber_outlined,
            size: 20,
            color: AppColors.warning,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            'متبقي ${product.stockQuantity} قطع فقط',
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.warning),
          ),
        ],
      );
    }

    return Row(
      children: [
        const Icon(
          Icons.check_circle_outline,
          size: 20,
          color: AppColors.success,
        ),
        const SizedBox(width: AppSpacing.xs),
        Text(
          'متوفر في المخزون',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.success),
        ),
      ],
    );
  }

  Widget _buildQuantitySelector(ProductDetailsLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('الكمية', style: AppTextStyles.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            _buildQuantityButton(
              Icons.remove,
              () => context.read<ProductDetailsCubit>().decrementQuantity(),
              enabled: state.selectedQuantity > 1,
            ),
            Container(
              width: 60,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.border),
              ),
              child: Center(
                child: Text(
                  '${state.selectedQuantity}',
                  style: AppTextStyles.titleMedium,
                ),
              ),
            ),
            _buildQuantityButton(
              Icons.add,
              () => context.read<ProductDetailsCubit>().incrementQuantity(),
              enabled: state.selectedQuantity < state.product.stockQuantity,
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              'الإجمالي: ${state.totalPrice.toStringAsFixed(2)} ر.س',
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.primaryAccent,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuantityButton(
    IconData icon,
    VoidCallback onPressed, {
    bool enabled = true,
  }) {
    return InkWell(
      onTap: enabled ? onPressed : null,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface : AppColors.surfaceVariant,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          icon,
          size: 20,
          color: enabled ? AppColors.textPrimary : AppColors.textDisabled,
        ),
      ),
    );
  }

  Widget _buildAddToCartButton(ProductDetailsLoaded? state) {
    final isAdding = state == null;

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        onPressed: isAdding
            ? null
            : () => context.read<ProductDetailsCubit>().addToCart(),
        icon: isAdding
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.textInverse,
                ),
              )
            : const Icon(Icons.shopping_cart_outlined),
        label: Text(isAdding ? 'جاري الإضافة...' : 'إضافة للسلة'),
      ),
    );
  }

  Widget _buildAdditionalInfo(dynamic product) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            Icons.inventory_2_outlined,
            'المخزون',
            '${product.stockQuantity} قطعة',
          ),
          if (product.sku.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildInfoRow(Icons.qr_code, 'رمز المنتج', product.sku),
          ],
          const SizedBox(height: AppSpacing.sm),
          _buildInfoRow(Icons.category_outlined, 'الفئة', product.category),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.sm),
        Text(
          '$label: ',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
        Text(value, style: AppTextStyles.bodySmall),
      ],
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
              onPressed: () => context.pop(),
              child: const Text('العودة'),
            ),
          ],
        ),
      ),
    );
  }
}
