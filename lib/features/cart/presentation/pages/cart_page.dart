import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../../../../core/widgets/responsive_container.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/cart_state.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CartCubit>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('سلة التسوق', style: AppTextStyles.titleLarge),
      ),
      body: BlocConsumer<CartCubit, CartState>(
        listener: (context, state) {
          if (state is CartError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CartLoading) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryAccent),
            );
          }

          if (state is CartLoaded) {
            if (state.cart.items.isEmpty) {
              return _buildEmptyCart();
            }

            return _buildCartContent(state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.shopping_cart_outlined,
              size: 80,
              color: AppColors.textDisabled,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'السلة فارغة',
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'ابدأ بإضافة منتجات لسلة التسوق',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: const Text('العودة للصفحة الرئيسية'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartContent(CartLoaded state) {
    final isMobile = AppBreakpoints.isMobile(context);
    final isTablet = AppBreakpoints.isTablet(context);

    if (isMobile || isTablet) {
      return _buildMobileLayout(state);
    } else {
      return _buildDesktopLayout(state);
    }
  }

  Widget _buildMobileLayout(CartLoaded state) {
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: state.cart.items.length,
            separatorBuilder: (context, index) =>
                const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) {
              final item = state.cart.items[index];
              return _buildCartItem(item);
            },
          ),
        ),
        _buildCartSummary(state),
      ],
    );
  }

  Widget _buildDesktopLayout(CartLoaded state) {
    return ResponsiveContainer(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'المنتجات (${state.cart.items.length})',
                    style: AppTextStyles.headlineSmall,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Expanded(
                    child: ListView.separated(
                      itemCount: state.cart.items.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppSpacing.md),
                      itemBuilder: (context, index) {
                        final item = state.cart.items[index];
                        return _buildCartItem(item);
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.xxl),
            SizedBox(width: 400, child: _buildCartSummary(state)),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItem(dynamic item) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 80,
            height: 100,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              border: Border.all(color: AppColors.border),
            ),
            child: item.imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: item.imageUrl!,
                    fit: BoxFit.cover,
                    placeholder: (context, url) =>
                        Container(color: AppColors.surfaceVariant),
                    errorWidget: (context, url, error) => const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.textDisabled,
                    ),
                  )
                : const Icon(
                    Icons.image_not_supported_outlined,
                    color: AppColors.textDisabled,
                  ),
          ),
          const SizedBox(width: AppSpacing.md),

          // Product Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: AppTextStyles.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                if (item.originalPrice > item.price) ...[
                  Text(
                    '${item.originalPrice.toStringAsFixed(2)} ر.س',
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textDisabled,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(
                  '${item.price.toStringAsFixed(2)} ر.س',
                  style: AppTextStyles.titleSmall.copyWith(
                    color: AppColors.primaryAccent,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                _buildQuantityControls(item),
              ],
            ),
          ),

          // Remove Button
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              _showRemoveDialog(item.productId);
            },
            color: AppColors.textSecondary,
            tooltip: 'إزالة',
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControls(dynamic item) {
    return Row(
      children: [
        _buildQuantityButton(Icons.remove, () {
          if (item.quantity > 1) {
            context.read<CartCubit>().updateQuantity(
              item.productId,
              item.quantity - 1,
            );
          }
        }, enabled: item.quantity > 1),
        Container(
          width: 50,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: Text('${item.quantity}', style: AppTextStyles.bodyMedium),
          ),
        ),
        _buildQuantityButton(Icons.add, () {
          context.read<CartCubit>().updateQuantity(
            item.productId,
            item.quantity + 1,
          );
        }),
        const SizedBox(width: AppSpacing.md),
        Text(
          'الإجمالي: ${item.totalPrice.toStringAsFixed(2)} ر.س',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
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
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: enabled ? AppColors.surface : AppColors.surfaceVariant,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(
          icon,
          size: 16,
          color: enabled ? AppColors.textPrimary : AppColors.textDisabled,
        ),
      ),
    );
  }

  Widget _buildCartSummary(CartLoaded state) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('ملخص الطلب', style: AppTextStyles.headlineSmall),
          const SizedBox(height: AppSpacing.lg),
          _buildSummaryRow(
            'المجموع الفرعي',
            '${state.cart.subtotal.toStringAsFixed(2)} ر.س',
          ),
          if (state.cart.totalDiscount > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildSummaryRow(
              'الخصم',
              '-${state.cart.totalDiscount.toStringAsFixed(2)} ر.س',
              valueColor: AppColors.success,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          _buildSummaryRow(
            'الشحن',
            'يتم حسابه لاحقاً',
            valueStyle: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Divider(height: AppSpacing.lg * 2),
          _buildSummaryRow(
            'المجموع الكلي',
            '${state.cart.total.toStringAsFixed(2)} ر.س',
            labelStyle: AppTextStyles.titleLarge,
            valueStyle: AppTextStyles.titleLarge.copyWith(
              color: AppColors.primaryAccent,
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () {
                // TODO: Navigate to checkout
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('صفحة الدفع قريباً')),
                );
              },
              child: const Text('المتابعة للدفع'),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextButton(
            onPressed: () => context.go('/'),
            child: const Text('متابعة التسوق'),
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildTrustBadges(),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    TextStyle? labelStyle,
    TextStyle? valueStyle,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style:
              labelStyle ??
              AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          value,
          style:
              valueStyle ??
              AppTextStyles.titleSmall.copyWith(color: valueColor),
        ),
      ],
    );
  }

  Widget _buildTrustBadges() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          _buildTrustItem(Icons.local_shipping_outlined, 'شحن آمن وسريع'),
          const SizedBox(height: AppSpacing.sm),
          _buildTrustItem(Icons.verified_user_outlined, 'ضمان الجودة'),
          const SizedBox(height: AppSpacing.sm),
          _buildTrustItem(Icons.lock_outline, 'دفع آمن'),
        ],
      ),
    );
  }

  Widget _buildTrustItem(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primaryAccent),
        const SizedBox(width: AppSpacing.xs),
        Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  void _showRemoveDialog(String productId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('إزالة المنتج'),
        content: const Text('هل تريد إزالة هذا المنتج من السلة؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<CartCubit>().removeItem(productId);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('إزالة'),
          ),
        ],
      ),
    );
  }
}
