import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../data/repositories/order_repository.dart';
import '../../../../data/repositories/product_repository.dart';
import '../../../../data/models/order_model.dart';
import '../../../../core/utils/price_formatter.dart';
import '../widgets/admin_layout.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  DateTime _startDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _endDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'التقارير والإحصائيات',
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Date Range Selector
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('من تاريخ', style: AppTextStyles.bodySmall),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          onPressed: () => _selectDate(context, true),
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(DateFormat('yyyy/MM/dd').format(_startDate)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('إلى تاريخ', style: AppTextStyles.bodySmall),
                        const SizedBox(height: 4),
                        OutlinedButton.icon(
                          onPressed: () => _selectDate(context, false),
                          icon: const Icon(Icons.calendar_today, size: 16),
                          label: Text(DateFormat('yyyy/MM/dd').format(_endDate)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Statistics Cards
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('orders')
                .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(_startDate))
                .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(_endDate))
                .snapshots(),
            builder: (context, orderSnapshot) {
              if (!orderSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final orders = orderSnapshot.data!.docs
                  .map((doc) => OrderModel.fromFirestore(doc))
                  .toList();

              final totalOrders = orders.length;
              final deliveredOrders = orders.where((o) => o.isDelivered).length;
              final cancelledOrders = orders.where((o) => o.isCancelled).length;
              final totalRevenue = orders
                  .where((o) => o.isDelivered)
                  .fold<double>(0, (sum, order) => sum + order.total);
              final totalProfit = orders
                  .where((o) => o.isDelivered)
                  .fold<double>(0, (sum, order) => sum + order.totalProfit);

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.shopping_bag,
                          title: 'إجمالي الطلبات',
                          value: '$totalOrders',
                          color: AppColors.info,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.check_circle,
                          title: 'تم التسليم',
                          value: '$deliveredOrders',
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.cancel,
                          title: 'ملغي',
                          value: '$cancelledOrders',
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.attach_money,
                          title: 'إجمالي المبيعات',
                          value: PriceFormatter.formatPriceAsInt(totalRevenue),
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.trending_up,
                          title: 'صافي الربح',
                          value: PriceFormatter.formatPriceAsInt(totalProfit),
                          color: AppColors.primaryAccent,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _buildStatCard(
                          icon: Icons.shopping_cart,
                          title: 'متوسط قيمة الطلب',
                          value: deliveredOrders > 0
                              ? PriceFormatter.formatPriceAsInt(totalRevenue / deliveredOrders)
                              : '0 L.E',
                          color: AppColors.warning,
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          // Products Statistics
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('products').snapshots(),
            builder: (context, productSnapshot) {
              if (!productSnapshot.hasData) {
                return const SizedBox.shrink();
              }

              final totalProducts = productSnapshot.data!.docs.length;
              final activeProducts = productSnapshot.data!.docs
                  .where((doc) => (doc.data() as Map<String, dynamic>)['isActive'] == true)
                  .length;
              final outOfStock = productSnapshot.data!.docs
                  .where((doc) => (doc.data() as Map<String, dynamic>)['stock'] == 0)
                  .length;
              final lowStock = productSnapshot.data!.docs
                  .where((doc) {
                    final stock = (doc.data() as Map<String, dynamic>)['stock'] as int;
                    return stock > 0 && stock < 10;
                  })
                  .length;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('إحصائيات المنتجات', style: AppTextStyles.titleLarge),
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: _buildSmallStatCard(
                              'إجمالي المنتجات',
                              '$totalProducts',
                              Icons.inventory_2,
                              AppColors.info,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSmallStatCard(
                              'منتجات نشطة',
                              '$activeProducts',
                              Icons.check_circle,
                              AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildSmallStatCard(
                              'نفذ من المخزون',
                              '$outOfStock',
                              Icons.remove_shopping_cart,
                              AppColors.error,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildSmallStatCard(
                              'مخزون منخفض',
                              '$lowStock',
                              Icons.warning,
                              AppColors.warning,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),

          // Best Selling Products
          _buildBestSellingProducts(),
          const SizedBox(height: AppSpacing.xl),

          // Recent Orders
          _buildRecentOrders(),
        ],
      ),
    );
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryAccent,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Widget _buildStatCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const Spacer(),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(title, style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
            )),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: AppTextStyles.headlineSmall.copyWith(
              fontWeight: FontWeight.bold,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildSmallStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            title,
            style: AppTextStyles.bodySmall.copyWith(
              color: AppColors.textSecondary,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBestSellingProducts() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('status', isEqualTo: 'delivered')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        // Calculate product sales
        final Map<String, Map<String, dynamic>> productSales = {};
        
        for (var doc in snapshot.data!.docs) {
          final order = OrderModel.fromFirestore(doc);
          for (var item in order.items) {
            if (!productSales.containsKey(item.productId)) {
              productSales[item.productId] = {
                'name': item.productNameAr ?? item.productName,
                'quantity': 0,
                'revenue': 0.0,
                'image': item.imageUrl,
              };
            }
            productSales[item.productId]!['quantity'] += item.quantity;
            productSales[item.productId]!['revenue'] += item.lineTotal;
          }
        }

        // Sort by quantity
        final sortedProducts = productSales.entries.toList()
          ..sort((a, b) => (b.value['quantity'] as int).compareTo(a.value['quantity'] as int));

        final top10 = sortedProducts.take(10).toList();

        if (top10.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Text('المنتجات الأكثر مبيعاً', style: AppTextStyles.titleLarge),
                  const SizedBox(height: 24),
                  const Text('لا توجد مبيعات بعد'),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.stars, color: AppColors.warning),
                    const SizedBox(width: 8),
                    Text('المنتجات الأكثر مبيعاً', style: AppTextStyles.titleLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                ...top10.asMap().entries.map((entry) {
                  final index = entry.key;
                  final product = entry.value;
                  final data = product.value;
                  
                  return Column(
                    children: [
                      if (index > 0) const Divider(),
                      ListTile(
                        leading: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: index < 3 ? AppColors.warning.withOpacity(0.2) : AppColors.primaryLight,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '${index + 1}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: index < 3 ? AppColors.warning : AppColors.primaryAccent,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            if (data['image'] != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  data['image'],
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      width: 50,
                                      height: 50,
                                      color: AppColors.border,
                                      child: const Icon(Icons.image),
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                        title: Text(data['name'], style: AppTextStyles.titleSmall),
                        subtitle: Text(
                          'المبيعات: ${PriceFormatter.formatPriceAsInt(data['revenue'])}',
                          style: AppTextStyles.bodySmall,
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${data['quantity']} قطعة',
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentOrders() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .orderBy('createdAt', descending: true)
          .limit(5)
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        final orders = snapshot.data!.docs
            .map((doc) => OrderModel.fromFirestore(doc))
            .toList();

        if (orders.isEmpty) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                children: [
                  Text('أحدث الطلبات', style: AppTextStyles.titleLarge),
                  const SizedBox(height: 24),
                  const Text('لا توجد طلبات بعد'),
                ],
              ),
            ),
          );
        }

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.schedule, color: AppColors.info),
                    const SizedBox(width: 8),
                    Text('أحدث الطلبات', style: AppTextStyles.titleLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                ...orders.asMap().entries.map((entry) {
                  final index = entry.key;
                  final order = entry.value;
                  
                  Color statusColor;
                  switch (order.status) {
                    case OrderStatus.pending:
                      statusColor = AppColors.warning;
                      break;
                    case OrderStatus.delivered:
                      statusColor = AppColors.success;
                      break;
                    case OrderStatus.cancelled:
                      statusColor = AppColors.error;
                      break;
                    default:
                      statusColor = AppColors.info;
                  }

                  return Column(
                    children: [
                      if (index > 0) const Divider(),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.shopping_bag, color: statusColor, size: 24),
                        ),
                        title: Text('طلب #${order.orderNumber}', style: AppTextStyles.titleSmall),
                        subtitle: Text(
                          '${order.shippingAddress.fullName} • ${DateFormat('yyyy/MM/dd HH:mm').format(order.createdAt)}',
                          style: AppTextStyles.bodySmall,
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              PriceFormatter.formatPriceAsInt(order.total),
                              style: AppTextStyles.titleSmall.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                order.statusDisplay,
                                style: AppTextStyles.labelSmall.copyWith(
                                  color: statusColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ),
        );
      },
    );
  }
}
