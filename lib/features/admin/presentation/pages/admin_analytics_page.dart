import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../data/models/product_model.dart';
import '../../../../data/models/order_model.dart';
import '../../../../core/utils/price_formatter.dart';

class AdminAnalyticsPage extends StatelessWidget {
  const AdminAnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('التحليلات والحسابات'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Inventory Statistics
            _buildInventoryStats(),
            
            const SizedBox(height: 32),
            
            // Sales Statistics
            _buildSalesStats(),
            
            const SizedBox(height: 32),
            
            // Orders Statistics
            _buildOrdersStats(),
          ],
        ),
      ),
    );
  }

  Widget _buildInventoryStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('products')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final products = snapshot.data!.docs
            .map((doc) => ProductModel.fromFirestore(doc))
            .toList();

        // Calculate inventory metrics
        double totalPurchaseValue = 0;
        double totalSalesValue = 0;
        double totalPotentialProfit = 0;
        int totalItems = 0;
        int totalProducts = products.length;
        int outOfStockProducts = 0;

        for (var product in products) {
          totalItems += product.stock;
          totalPurchaseValue += product.inventoryValue;
          totalSalesValue += product.potentialRevenue;
          totalPotentialProfit += product.potentialProfit;
          
          if (product.stock == 0) {
            outOfStockProducts++;
          }
        }

        return _buildStatsCard(
          title: '📦 إحصائيات المخزون',
          children: [
            _buildStatRow('إجمالي المنتجات', '$totalProducts منتج'),
            _buildStatRow('إجمالي القطع', '$totalItems قطعة'),
            _buildStatRow('منتجات نفذت', '$outOfStockProducts منتج', 
                color: outOfStockProducts > 0 ? AppColors.error : null),
            const Divider(height: 32),
            _buildStatRow(
              'القيمة الشرائية للمخزون',
              PriceFormatter.formatPriceAsInt(totalPurchaseValue),
              isAmount: true,
            ),
            _buildStatRow(
              'القيمة البيعية المتوقعة',
              PriceFormatter.formatPriceAsInt(totalSalesValue),
              isAmount: true,
            ),
            _buildStatRow(
              'الربح المتوقع (لو بيعت كلها)',
              PriceFormatter.formatPriceAsInt(totalPotentialProfit),
              isAmount: true,
              color: AppColors.success,
            ),
          ],
        );
      },
    );
  }

  Widget _buildSalesStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('status', isEqualTo: 'completed')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final completedOrders = snapshot.data!.docs;
        
        double totalRevenue = 0;
        double totalProfit = 0;
        int totalItemsSold = 0;

        for (var orderDoc in completedOrders) {
          final data = orderDoc.data() as Map<String, dynamic>;
          final orderTotal = (data['total'] ?? 0).toDouble();
          totalRevenue += orderTotal;
          
          // Calculate items sold
          final items = data['items'] as List? ?? [];
          for (var item in items) {
            totalItemsSold += (item['quantity'] ?? 0) as int;
          }
        }

        // Note: Profit calculation requires knowing purchase price at time of sale
        // This is simplified - in production you'd store this in the order

        return _buildStatsCard(
          title: '💰 إحصائيات المبيعات',
          children: [
            _buildStatRow('عدد الطلبات المكتملة', '${completedOrders.length} طلب'),
            _buildStatRow('إجمالي القطع المباعة', '$totalItemsSold قطعة'),
            const Divider(height: 32),
            _buildStatRow(
              'إجمالي المبيعات',
              PriceFormatter.formatPriceAsInt(totalRevenue),
              isAmount: true,
              color: AppColors.success,
            ),
            _buildStatRow(
              'متوسط قيمة الطلب',
              completedOrders.isEmpty 
                  ? 'لا يوجد'
                  : PriceFormatter.formatPriceAsInt(totalRevenue / completedOrders.length),
              isAmount: completedOrders.isNotEmpty,
            ),
          ],
        );
      },
    );
  }

  Widget _buildOrdersStats() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final allOrders = snapshot.data!.docs;
        
        int pendingOrders = 0;
        int processingOrders = 0;
        int completedOrders = 0;
        int cancelledOrders = 0;

        for (var orderDoc in allOrders) {
          final status = (orderDoc.data() as Map<String, dynamic>)['status'] ?? '';
          switch (status) {
            case 'pending':
              pendingOrders++;
              break;
            case 'processing':
              processingOrders++;
              break;
            case 'completed':
              completedOrders++;
              break;
            case 'cancelled':
              cancelledOrders++;
              break;
          }
        }

        return _buildStatsCard(
          title: '📊 إحصائيات الطلبات',
          children: [
            _buildStatRow('إجمالي الطلبات', '${allOrders.length} طلب'),
            const Divider(height: 32),
            _buildStatRow('طلبات قيد الانتظار', '$pendingOrders طلب',
                color: pendingOrders > 0 ? AppColors.warning : null),
            _buildStatRow('طلبات قيد المعالجة', '$processingOrders طلب',
                color: processingOrders > 0 ? AppColors.info : null),
            _buildStatRow('طلبات مكتملة', '$completedOrders طلب',
                color: completedOrders > 0 ? AppColors.success : null),
            _buildStatRow('طلبات ملغاة', '$cancelledOrders طلب',
                color: cancelledOrders > 0 ? AppColors.error : null),
          ],
        );
      },
    );
  }

  Widget _buildStatsCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(24),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.titleLarge.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          ...children,
        ],
      ),
    );
  }

  Widget _buildStatRow(
    String label,
    String value, {
    bool isAmount = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: AppTextStyles.titleMedium.copyWith(
              fontWeight: FontWeight.bold,
              color: color ?? (isAmount ? AppColors.primaryAccent : AppColors.textPrimary),
              fontSize: isAmount ? 18 : 16,
            ),
          ),
        ],
      ),
    );
  }
}
