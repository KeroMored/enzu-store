import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../app/theme/app_spacing.dart';
import '../../data/models/product_model.dart';
import '../../core/utils/price_formatter.dart';
import '../animations/motion_constants.dart';
import 'optimized_image.dart';

class ProductCard extends StatefulWidget {
  final ProductModel product;
  final VoidCallback? onTap;
  final bool showAddToCart;

  const ProductCard({
    super.key,
    required this.product,
    this.onTap,
    this.showAddToCart = true,
  });

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _imageScaleController;
  late Animation<double> _imageScaleAnimation;
  bool _showSecondImage = false;

  @override
  void initState() {
    super.initState();
    _imageScaleController = AnimationController(
      duration: MotionConstants.durationStandard,
      vsync: this,
    );

    _imageScaleAnimation = Tween<double>(begin: 1.0, end: 1.05).animate(
      CurvedAnimation(
        parent: _imageScaleController,
        curve: MotionConstants.curveEaseOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _imageScaleController.dispose();
    super.dispose();
  }

  void _handleHoverChange(bool hovering) {
    setState(() {
      _isHovered = hovering;
      // Show second image on hover if available
      if (hovering && _hasSecondImage()) {
        _showSecondImage = true;
      } else {
        _showSecondImage = false;
      }
    });
    
    // Only do zoom animation if no second image
    if (!_hasSecondImage()) {
      if (hovering) {
        _imageScaleController.forward();
      } else {
        _imageScaleController.reverse();
      }
    }
  }

  bool _hasSecondImage() {
    return widget.product.images.length > 1;
  }

  String _getCurrentImage() {
    if (_showSecondImage && _hasSecondImage()) {
      return widget.product.images[1]; // Second image
    }
    return widget.product.primaryImage ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _handleHoverChange(true),
      onExit: (_) => _handleHoverChange(false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap:
            widget.onTap ??
            () {
              final id = widget.product.id;
              if (id != null) {
                context.go('/product/$id');
              }
            },
        child: AnimatedContainer(
          duration: MotionConstants.durationFast,
          curve: MotionConstants.curveEaseOutCubic,
          transform: Matrix4.identity()
            ..translate(0.0, _isHovered ? -4.0 : 0.0, 0.0)
            ..scale(_isPressed ? 0.98 : 1.0),
          decoration: BoxDecoration(
            color: widget.product.isSpecialOffer 
                ? const Color(0xFFFFFBF5) // Warm cream background for offers
                : AppColors.surface,
            border: Border.all(
              color: widget.product.isSpecialOffer 
                  ? AppColors.gold 
                  : (_isHovered ? AppColors.borderDark : AppColors.border),
              width: widget.product.isSpecialOffer ? 2.5 : 1,
            ),
            borderRadius: BorderRadius.circular(4),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: widget.product.isSpecialOffer
                          ? AppColors.gold.withOpacity(0.35)
                          : AppColors.textPrimary.withOpacity(0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : widget.product.isSpecialOffer
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ]
                    : null,
          ),
          // استخدام IntrinsicHeight عشان الكارد ياخد الارتفاع المطلوب بالضبط
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Product Image - Fixed aspect ratio
                AspectRatio(
                  aspectRatio: 1.0, // Square image
                  child: _buildProductImage(),
                ),

                // Product Info - Takes remaining space with proper constraints
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Product Name (Arabic) - 3 lines max
                      Text(
                        widget.product.nameAr,
                        style: AppTextStyles.titleMedium.copyWith(
                          fontSize: 11,
                          height: 1.3,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 6),

                      // Product Price - In one line
                      _buildPriceSection(),

                      // Stock Status
                      if (!widget.product.isInStock) ...[
                        const SizedBox(height: 6),
                        _buildStockBadge(),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProductImage() {
    final hasSecondImage = _hasSecondImage();
    final currentImage = _getCurrentImage();
    
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image with scale animation (only when no second image)
          if (currentImage.isNotEmpty)
            AnimatedBuilder(
              animation: _imageScaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: hasSecondImage ? 1.0 : _imageScaleAnimation.value,
                  child: child,
                );
              },
              child: OptimizedImage(
                key: ValueKey('${widget.product.id}_$currentImage'),
                imageUrl: currentImage,
                fit: BoxFit.cover,
                placeholder: Container(
                  color: AppColors.surfaceVariant,
                  child: Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 800),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: 0.3 + (value * 0.4),
                          child: const CircularProgressIndicator(
                            color: AppColors.primaryAccent,
                            strokeWidth: 2,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                errorWidget: _buildImagePlaceholder(),
              ),
            )
          else
            _buildImagePlaceholder(),

          // Offer Badge - Top RIGHT corner (لازق في اليمين فوق) - OPTIONAL
          if (widget.product.isSpecialOffer && 
              widget.product.offerBadge != null && 
              widget.product.offerBadge!.isNotEmpty)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(4),
                  ),
                ),
                child: Text(
                  widget.product.offerBadge!,
                  style: AppTextStyles.badge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),

          // Best Seller Badge - Top RIGHT (below offer badge if exists)
          if (widget.product.isBestSeller)
            Positioned(
              top: (widget.product.isSpecialOffer && 
                    widget.product.offerBadge != null && 
                    widget.product.offerBadge!.isNotEmpty) ? 32 : 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF6B35), // Orange/Red color for best seller
                  borderRadius: BorderRadius.only(
                    bottomLeft: (widget.product.isSpecialOffer && 
                                 widget.product.offerBadge != null && 
                                 widget.product.offerBadge!.isNotEmpty)
                        ? const Radius.circular(4) 
                        : const Radius.circular(4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '🔥',
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Best Seller',
                      style: AppTextStyles.badge.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Discount Badge - Top LEFT corner (لازق في الشمال فوق، مستطيل)
          if (widget.product.isSpecialOffer && 
              widget.product.originalPrice != null &&
              widget.product.discountPercentage != null)
            Positioned(
              top: 0,
              left: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: const BoxDecoration(
                  color: AppColors.gold,
                  // No border radius - مستطيل
                  borderRadius: BorderRadius.only(
                    bottomRight: Radius.circular(4),
                  ),
                ),
                child: Text(
                  '-${widget.product.discountPercentage}%',
                  style: AppTextStyles.badge.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppColors.surfaceVariant,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 48,
            color: AppColors.textDisabled,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'No Image',
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceSection() {
    if (widget.product.isSpecialOffer && widget.product.originalPrice != null) {
      // Special Offer Price Display - في سطر واحد
      return Row(
        children: [
          // New Price - Gold (الأول)
          Text(
            PriceFormatter.formatPriceAsInt(widget.product.price),
            style: AppTextStyles.priceMedium.copyWith(
              color: AppColors.gold,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 6),
          // Original Price - Crossed out (جنبه)
          Text(
            PriceFormatter.formatPriceAsInt(widget.product.originalPrice!),
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary.withOpacity(0.6),
              fontSize: 10,
              decoration: TextDecoration.lineThrough,
              decorationThickness: 1.5,
            ),
          ),
        ],
      );
    } else {
      // Regular Price Display
      return Text(
        PriceFormatter.formatPriceAsInt(widget.product.price),
        style: AppTextStyles.priceMedium.copyWith(
          color: AppColors.primaryAccent,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      );
    }
  }

  Widget _buildStockBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: AppColors.outOfStockLight,
        border: Border.all(color: AppColors.outOfStock, width: 1),
      ),
      child: Text(
        'OUT OF STOCK',
        style: AppTextStyles.labelSmall.copyWith(
          color: AppColors.outOfStock,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
