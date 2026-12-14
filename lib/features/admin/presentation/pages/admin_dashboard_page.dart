import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/theme/app_spacing.dart';
import '../../../../app/theme/app_breakpoints.dart';
import '../widgets/admin_layout.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      title: 'لوحة التحكم',
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stats Cards
            _buildStatsGrid(context),
            const SizedBox(height: AppSpacing.xl),

            // Quick Actions & Recent Activity
            _buildQuickActionsAndActivity(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsGrid(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);
    final isTablet = AppBreakpoints.isTablet(context);

    final crossAxisCount = isMobile
        ? 1
        : isTablet
        ? 2
        : 4;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount,
      childAspectRatio: isMobile ? 4 : 2,
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      children: [
        _buildStatCard(
          icon: Icons.shopping_bag_outlined,
          label: 'طلبات اليوم',
          value: '0',
          color: AppColors.info,
          onTap: () => context.push('/admin/orders'),
        ),
        _buildStatCard(
          icon: Icons.pending_outlined,
          label: 'طلبات قيد الانتظار',
          value: '0',
          color: AppColors.warning,
          onTap: () => context.push('/admin/orders?status=pending'),
        ),
        _buildStatCard(
          icon: Icons.inventory_outlined,
          label: 'منتجات منخفضة المخزون',
          value: '0',
          color: AppColors.error,
          onTap: () => context.push('/admin/inventory?filter=low'),
        ),
        _buildStatCard(
          icon: Icons.attach_money,
          label: 'مبيعات اليوم',
          value: '0 ج.م',
          color: AppColors.success,
          onTap: () => context.push('/admin/reports'),
        ),
      ],
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(color: color.withOpacity(0.1)),
              child: Icon(icon, color: color, size: 32),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    label,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    value,
                    style: AppTextStyles.headlineMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsAndActivity(BuildContext context) {
    final isMobile = AppBreakpoints.isMobile(context);

    if (isMobile) {
      return Column(
        children: [
          _buildQuickActions(context),
          const SizedBox(height: AppSpacing.lg),
          _buildRecentActivity(context),
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 1, child: _buildQuickActions(context)),
        const SizedBox(width: AppSpacing.lg),
        Expanded(flex: 2, child: _buildRecentActivity(context)),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('إجراءات سريعة', style: AppTextStyles.titleLarge),
          const SizedBox(height: AppSpacing.lg),
          _buildQuickActionItem(
            icon: Icons.add_box_outlined,
            label: 'إضافة منتج جديد',
            onTap: () => context.push('/admin/products/new'),
          ),
          _buildQuickActionItem(
            icon: Icons.shopping_cart_outlined,
            label: 'عرض الطلبات',
            onTap: () => context.push('/admin/orders'),
          ),
          _buildQuickActionItem(
            icon: Icons.inventory_outlined,
            label: 'إدارة المخزون',
            onTap: () => context.push('/admin/inventory'),
          ),
          _buildQuickActionItem(
            icon: Icons.people_outline,
            label: 'الموردين',
            onTap: () => context.push('/admin/suppliers'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryAccent, size: 24),
            const SizedBox(width: AppSpacing.md),
            Expanded(child: Text(label, style: AppTextStyles.bodyMedium)),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textSecondary,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('النشاط الأخير', style: AppTextStyles.titleLarge),
              TextButton(
                onPressed: () => context.push('/admin/orders'),
                child: const Text('عرض الكل'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          _buildEmptyState(),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          children: [
            Icon(Icons.inbox_outlined, size: 64, color: AppColors.textDisabled),
            const SizedBox(height: AppSpacing.md),
            Text(
              'لا يوجد نشاط حديث',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
