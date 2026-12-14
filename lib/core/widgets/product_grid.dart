import 'package:flutter/material.dart';
import '../../app/theme/app_breakpoints.dart';
import '../../app/theme/app_spacing.dart';
import '../../data/models/product_model.dart';
import '../animations/staggered_grid_item.dart';
import 'product_card.dart';

class ProductGrid extends StatelessWidget {
  final List<ProductModel> products;
  final Function(ProductModel)? onProductTap;
  final bool isLoading;
  final int? crossAxisCount;

  const ProductGrid({
    super.key,
    required this.products,
    this.onProductTap,
    this.isLoading = false,
    this.crossAxisCount,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingGrid(context);
    }

    final columnCount =
        crossAxisCount ?? AppBreakpoints.getProductGridColumns(context);
    final gridSpacing = _getGridSpacing(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        childAspectRatio: 0.65, // Adjusted for product card with info
        crossAxisSpacing: gridSpacing,
        mainAxisSpacing: gridSpacing,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return StaggeredGridItem(
          index: index,
          columnCount: columnCount,
          child: ProductCard(
            product: product,
            onTap: onProductTap != null ? () => onProductTap!(product) : null,
          ),
        );
      },
    );
  }

  Widget _buildLoadingGrid(BuildContext context) {
    final columnCount =
        crossAxisCount ?? AppBreakpoints.getProductGridColumns(context);
    final gridSpacing = _getGridSpacing(context);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columnCount,
        childAspectRatio: 0.65,
        crossAxisSpacing: gridSpacing,
        mainAxisSpacing: gridSpacing,
      ),
      itemCount: 8, // Show 8 skeleton cards
      itemBuilder: (context, index) => const _ProductCardSkeleton(),
    );
  }

  double _getGridSpacing(BuildContext context) {
    if (AppBreakpoints.isMobile(context)) {
      return AppSpacing.gridGapSmall;
    } else if (AppBreakpoints.isTablet(context)) {
      return AppSpacing.gridGapMedium;
    } else {
      return AppSpacing.gridGapLarge;
    }
  }
}

class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE8E4DC), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton
          Expanded(flex: 3, child: Container(color: const Color(0xFFF8F6F1))),

          // Info skeleton
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 16,
                  width: double.infinity,
                  color: const Color(0xFFF8F6F1),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 16,
                  width: 120,
                  color: const Color(0xFFF8F6F1),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 20,
                  width: 80,
                  color: const Color(0xFFF8F6F1),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
