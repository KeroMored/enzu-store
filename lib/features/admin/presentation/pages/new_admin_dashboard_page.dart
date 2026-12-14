import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/order_model.dart';
import '../../../../core/utils/price_formatter.dart';
import '../widgets/admin_layout.dart';

class NewAdminDashboardPage extends StatelessWidget {
  const NewAdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    final isTablet = screenWidth >= 768 && screenWidth < 1024;

    return AdminLayout(
      title: 'لوحة التحكم',
      child: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16 : 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQuickStats(context, isMobile, isTablet),
            const SizedBox(height: 32),
            _buildRecentOrders(context, isMobile),
            const SizedBox(height: 32),
            _buildLowStockProducts(context, isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context, bool isMobile, bool isTablet) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, productSnapshot) {
        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('orders').snapshots(),
          builder: (context, orderSnapshot) {
            if (!productSnapshot.hasData || !orderSnapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final products = productSnapshot.data!.docs
                .map((doc) => ProductModel.fromFirestore(doc))
                .toList();

            final orders = orderSnapshot.data!.docs;

            int totalProducts = products.length;
            int totalOrders = orders.length;
            int pendingOrders = 0;
            double totalRevenue = 0;

            for (var orderDoc in orders) {
              final data = orderDoc.data() as Map<String, dynamic>;
              final status = data['status'] ?? '';
              
              if (status == 'pending') {
                pendingOrders++;
              }
              
              if (status == 'delivered' || status == 'completed') {
                totalRevenue += (data['total'] ?? 0).toDouble();
              }
            }

            int outOfStock = products.where((p) => p.stock == 0).length;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isMobile ? 2 : (isTablet ? 3 : 4),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isMobile ? 1.2 : 1.5,
              children: [
                _buildStatCard(
                  context,
                  icon: Icons.inventory_2,
                  title: 'إجمالي المنتجات',
                  value: '$totalProducts',
                  color: AppColors.info,
                  onTap: () => context.push('/admin/products'),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.shopping_bag,
                  title: 'إجمالي الطلبات',
                  value: '$totalOrders',
                  color: AppColors.primaryAccent,
                  onTap: () => context.push('/admin/orders'),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.pending_actions,
                  title: 'طلبات قيد الانتظار',
                  value: '$pendingOrders',
                  color: AppColors.warning,
                  onTap: () => context.push('/admin/orders'),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.attach_money,
                  title: 'إجمالي المبيعات',
                  value: PriceFormatter.formatPriceAsInt(totalRevenue),
                  color: AppColors.success,
                  onTap: () => context.push('/admin/analytics'),
                ),
                _buildStatCard(
                  context,
                  icon: Icons.warning_amber,
                  title: 'منتجات نفذت',
                  value: '$outOfStock',
                  color: AppColors.error,
                  onTap: () => context.push('/admin/inventory'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowLight,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: color),
            const SizedBox(height: 12),
            Text(
              value,
              style: AppTextStyles.headlineMedium.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders(BuildContext context, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'أحدث الطلبات',
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/admin/orders'),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .orderBy('createdAt', descending: true)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'لا توجد طلبات',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.docs.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final order = OrderModel.fromFirestore(snapshot.data!.docs[index]);
                  return _buildOrderItem(context, order);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, OrderModel order) {
    return InkWell(
      onTap: () => context.push('/admin/orders'),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _getStatusColor(order.status.name).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                color: _getStatusColor(order.status.name),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'طلب #${order.orderNumber}',
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    order.shippingAddress.fullName,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  PriceFormatter.formatPriceAsInt(order.total),
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.primaryAccent,
                  ),
                ),
                Text(
                  order.statusDisplay,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: _getStatusColor(order.status.name),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLowStockProducts(BuildContext context, bool isMobile) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'منتجات قليلة المخزون',
                style: AppTextStyles.titleLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () => context.push('/admin/inventory'),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('products')
                .where('stock', isLessThanOrEqualTo: 5)
                .limit(5)
                .snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(
                      'جميع المنتجات متوفرة',
                      style: AppTextStyles.bodyLarge.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: snapshot.data!.docs.length,
                separatorBuilder: (context, index) => const Divider(height: 24),
                itemBuilder: (context, index) {
                  final product = ProductModel.fromFirestore(snapshot.data!.docs[index]);
                  return _buildLowStockItem(context, product);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLowStockItem(BuildContext context, ProductModel product) {
    return InkWell(
      onTap: () => context.push('/admin/products'),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: product.primaryImage != null
                  ? Image.network(
                      product.primaryImage!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 48,
                          height: 48,
                          color: AppColors.surfaceVariant,
                          child: const Icon(Icons.image_not_supported),
                        );
                      },
                    )
                  : Container(
                      width: 48,
                      height: 48,
                      color: AppColors.surfaceVariant,
                      child: const Icon(Icons.image_not_supported),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.nameAr,
                    style: AppTextStyles.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    PriceFormatter.formatPriceAsInt(product.price),
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: product.stock == 0
                    ? AppColors.error.withOpacity(0.1)
                    : AppColors.warning.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: product.stock == 0 ? AppColors.error : AppColors.warning,
                ),
              ),
              child: Text(
                product.stock == 0 ? 'نفذ' : '${product.stock} قطعة',
                style: AppTextStyles.labelSmall.copyWith(
                  color: product.stock == 0 ? AppColors.error : AppColors.warning,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
      case 'processing':
      case 'preparing':
        return AppColors.info;
      case 'shipped':
        return AppColors.info;
      case 'delivered':
      case 'completed':
        return AppColors.success;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}
